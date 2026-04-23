#!/usr/bin/env ruby
# frozen_string_literal: true

require "fileutils"
require "open3"
require "tempfile"

class PdfPageExtractor
  def extract(pdf_path, output_dir)
    raise "pdftotext is required but was not found" unless command_available?("pdftotext")

    FileUtils.mkdir_p(output_dir)

    pages = extract_pages(pdf_path)
    write_pages(output_dir, pages)
    pages
  end

  private

  def extract_pages(pdf_path)
    Tempfile.create(["book", ".txt"]) do |tmp|
      tmp.close
      run_command("pdftotext", "-layout", pdf_path, tmp.path)

      pages = File.read(tmp.path).split("\f", -1)
      pages.pop if pages.last&.strip&.empty?
      pages
    end
  end

  def write_pages(output_dir, pages)
    combined = []

    pages.each_with_index do |page_text, index|
      page_number = index + 1
      clean_page = page_text.rstrip

      File.write(File.join(output_dir, format("page-%03d.txt", page_number)), clean_page + "\n")
      combined << "=== Page #{page_number} ==="
      combined << clean_page
      combined << ""
    end

    File.write(File.join(output_dir, "book.pdf.txt"), combined.join("\n").sub(/\n+\z/, "\n"))
  end

  def command_available?(name)
    system("command", "-v", name, out: File::NULL, err: File::NULL)
  end

  def run_command(*command)
    _stdout, stderr, status = Open3.capture3(*command)
    raise "#{command.join(" ")} failed: #{stderr}" unless status.success?
  end
end

class ExtractPdfPagesCLI
  USAGE = "Usage: ruby scripts/extract_pdf_pages.rb PDF_PATH OUTPUT_DIR"

  def initialize(extractor: PdfPageExtractor.new)
    @extractor = extractor
  end

  def run(argv)
    pdf_path, output_dir = parse_args(argv)
    pages = @extractor.extract(pdf_path, output_dir)

    puts "pages=#{pages.size}"
    puts "output_dir=#{output_dir}"
  rescue Errno::ENOENT, Errno::EACCES, RuntimeError => e
    warn e.message
    exit 1
  end

  private

  def parse_args(argv)
    abort_with_usage("Expected 2 arguments, got #{argv.length}") unless argv.length == 2

    pdf_path, output_dir = argv
    abort_with_usage("Input PDF file does not exist: #{pdf_path}") unless File.file?(pdf_path)

    [pdf_path, output_dir]
  end

  def abort_with_usage(message)
    warn message
    warn USAGE
    exit 1
  end
end

ExtractPdfPagesCLI.new.run(ARGV) if $PROGRAM_NAME == __FILE__
