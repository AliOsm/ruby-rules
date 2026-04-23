#!/usr/bin/env ruby
# frozen_string_literal: true

require "cgi"
require "fileutils"
require "json"
require "open3"

class EpubChapterExtractor
  def extract(epub_path, output_dir)
    FileUtils.mkdir_p(output_dir)

    entries = chapter_entries(epub_path)
    raise "No chapter-like XHTML/HTML files found in ePUB" if entries.empty?

    index = write_chapters(epub_path, output_dir, entries)
    File.write(File.join(output_dir, "chapter_index.json"), JSON.pretty_generate(index) + "\n")

    index
  end

  private

  def write_chapters(epub_path, output_dir, entries)
    entries.each_with_index.filter_map do |entry, index_number|
      text = html_to_text(run_command("unzip", "-p", epub_path, entry))
      next if text.empty?

      chapter_number = index_number + 1
      filename = format("ch%02d.txt", chapter_number)
      File.write(File.join(output_dir, filename), text + "\n")

      {
        "number" => chapter_number,
        "title" => title_for(text, File.basename(entry)),
        "source_entry" => entry,
        "text_file" => filename
      }
    end
  end

  def chapter_entries(epub_path)
    content_entries = epub_entries(epub_path).select { |entry| html_entry?(entry) && !ignored_entry?(entry) }
    likely_entries = content_entries.select { |entry| likely_chapter_entry?(entry) }

    likely_entries.empty? ? content_entries : likely_entries
  end

  def epub_entries(epub_path)
    run_command("unzip", "-Z1", epub_path).lines.map(&:chomp)
  end

  def html_entry?(entry)
    entry.match?(/\.(xhtml|html?)\z/i)
  end

  def ignored_entry?(entry)
    basename = File.basename(entry)
    return true if entry.match?(/toc|cover|preface|frontmatter|backmatter|assessment/i)
    return true if basename.match?(/(?:^|[_-])(?:fm|section)(?:[_-]|\.)/i)

    false
  end

  def likely_chapter_entry?(entry)
    File.basename(entry, ".*").match?(/chapter|chap|ch\d+|\A\d+|_\d{1,3}(?:_|$)/i)
  end

  def html_to_text(html)
    text = html.dup
    text.gsub!(/<script\b.*?<\/script>/im, " ")
    text.gsub!(/<style\b.*?<\/style>/im, " ")
    text.gsub!(/<(h[1-6]|p|li|br|div|tr|section|article)\b[^>]*>/i, "\n")
    text.gsub!(/<[^>]+>/m, " ")
    text = CGI.unescapeHTML(text)
    text.gsub!(/\u00a0/, " ")
    text.lines.map { |line| line.gsub(/[ \t]+/, " ").strip }.reject(&:empty?).join("\n")
  end

  def title_for(text, fallback)
    first_line = text.lines.find { |line| !line.strip.empty? }.to_s.strip
    first_line.empty? ? fallback : first_line
  end

  def run_command(*command)
    stdout, stderr, status = Open3.capture3(*command)
    raise "#{command.join(" ")} failed: #{stderr}" unless status.success?

    stdout
  end
end

class ExtractEpubChaptersCLI
  USAGE = "Usage: ruby scripts/extract_epub_chapters.rb EPUB_PATH OUTPUT_DIR"

  def initialize(extractor: EpubChapterExtractor.new)
    @extractor = extractor
  end

  def run(argv)
    epub_path, output_dir = parse_args(argv)
    index = @extractor.extract(epub_path, output_dir)

    puts "chapters=#{index.size}"
    puts "output_dir=#{output_dir}"
  rescue Errno::ENOENT, Errno::EACCES, RuntimeError => e
    warn e.message
    exit 1
  end

  private

  def parse_args(argv)
    abort_with_usage("Expected 2 arguments, got #{argv.length}") unless argv.length == 2

    epub_path, output_dir = argv
    abort_with_usage("Input ePUB file does not exist: #{epub_path}") unless File.file?(epub_path)

    [epub_path, output_dir]
  end

  def abort_with_usage(message)
    warn message
    warn USAGE
    exit 1
  end
end

ExtractEpubChaptersCLI.new.run(ARGV) if $PROGRAM_NAME == __FILE__
