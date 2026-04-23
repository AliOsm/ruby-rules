#!/usr/bin/env ruby
# frozen_string_literal: true

require "json"
require "tempfile"

class MarkdownRenderer
  def render(data)
    lines = []
    book = required_value(data, "book", "root")

    lines << "# #{book} Rules"
    lines << ""
    lines << "Source-faithful extraction from *#{book}* by #{required_value(data, "author", "root")}."
    lines << ""

    required_value(data, "chapters", "root").each do |chapter|
      lines.concat(render_chapter(chapter))
    end

    normalize_trailing_newline(lines.join("\n"))
  end

  private

  def render_chapter(chapter)
    chapter_number = required_value(chapter, "chapter_number", "chapter")
    chapter_title = required_value(chapter, "chapter_title", "chapter #{chapter_number}")
    lines = [
      "## Chapter #{chapter_number}: #{chapter_title}",
      ""
    ]

    required_value(chapter, "rules", "chapter #{chapter_number}").each do |rule|
      lines.concat(render_rule(rule, chapter_number))
    end

    lines
  end

  def render_rule(rule, chapter_number)
    code = required_value(rule, "code", "chapter #{chapter_number} rule")
    title = required_value(rule, "title", "rule #{code}")
    lines = [
      "### #{code} #{title}",
      "",
      field("Rule", required_value(rule, "rule", "rule #{code}"))
    ]

    add_optional_field(lines, "Why", rule["why"])
    add_optional_line(lines, render_reference(rule, code))
    add_optional_field(lines, "Note", rule["source_note"])
    add_optional_line(lines, render_example(rule["example"]))

    lines << ""
    lines
  end

  def render_reference(rule, code)
    page_start = rule["page_start"]
    page_end = rule["page_end"]
    return nil unless page_start && page_end

    pages = page_start == page_end ? "p. #{page_start}" : "pp. #{page_start}-#{page_end}"
    field("Reference", "Chapter #{required_value(rule, "chapter_number", "rule #{code}")}, #{pages}")
  end

  def render_example(example)
    example = example.to_s
    return nil if example.strip.empty?

    [
      field("Example"),
      "",
      "```#{code_fence_language(example)}",
      *example.each_line.map(&:chomp),
      "```"
    ]
  end

  def code_fence_language(example)
    first_line = example.each_line.find { |line| !line.strip.empty? }.to_s.strip

    return "yaml" if first_line == "AllCops:"
    return "sh" if first_line.start_with?("ruby ")
    return "sql" if first_line.start_with?("CREATE TABLE", "SELECT ")

    "ruby"
  end

  def add_optional_field(lines, label, value)
    value = value.to_s
    lines << field(label, value) unless value.empty?
  end

  def add_optional_line(lines, value)
    lines.concat(Array(value)) if value
  end

  def field(label, value = nil)
    value ? "**#{label}:** #{value}  " : "**#{label}:**"
  end

  def normalize_trailing_newline(markdown)
    markdown.sub(/\n+\z/, "\n")
  end

  def required_value(hash, key, context)
    hash.fetch(key) do
      raise KeyError, "Missing #{key.inspect} in #{context}"
    end
  end
end

class RenderMarkdownCLI
  USAGE = "Usage: ruby scripts/render_markdown.rb INPUT_JSON [OUTPUT_MARKDOWN]"

  def initialize(renderer: MarkdownRenderer.new)
    @renderer = renderer
  end

  def run(argv)
    input_path, output_path = parse_args(argv)
    markdown = @renderer.render(load_json(input_path))

    if output_path
      write_atomically(output_path, markdown)
    else
      print markdown
    end
  rescue JSON::ParserError, KeyError, Errno::ENOENT, Errno::EACCES => e
    warn e.message
    exit 1
  end

  private

  def parse_args(argv)
    abort_with_usage("Expected 1 or 2 arguments, got #{argv.length}") unless (1..2).cover?(argv.length)

    input_path, output_path = argv
    abort_with_usage("Input JSON file does not exist: #{input_path}") unless File.file?(input_path)

    [input_path, output_path]
  end

  def load_json(path)
    JSON.parse(File.read(path))
  end

  def write_atomically(path, content)
    directory = File.dirname(path)
    basename = File.basename(path)

    Tempfile.create([".#{basename}.", ".tmp"], directory) do |file|
      file.write(content)
      file.flush
      file.fsync
      File.rename(file.path, path)
    end
  end

  def abort_with_usage(message)
    warn message
    warn USAGE
    exit 1
  end
end

RenderMarkdownCLI.new.run(ARGV) if $PROGRAM_NAME == __FILE__
