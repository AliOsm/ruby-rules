#!/usr/bin/env ruby
# frozen_string_literal: true

require "json"
require_relative "render_markdown"

class RulesValidator
  REQUIRED_ROOT_FIELDS = %w[book author chapters].freeze
  REQUIRED_CHAPTER_FIELDS = %w[chapter_number chapter_title rules].freeze

  REQUIRED_RULE_FIELDS = %w[
    code
    title
    rule
    chapter_number
    chapter_title
    page_start
    page_end
    source_note
    why
    example
    example_kind
  ].freeze

  ALLOWED_EXAMPLE_KINDS = ["", "good", "good_bad"].freeze

  attr_reader :errors, :warnings

  def initialize(data, markdown: nil)
    @data = data
    @markdown = markdown
    @errors = []
    @warnings = []
  end

  def validate
    validate_root
    validate_chapters
    validate_markdown if @markdown
    self
  end

  def ok?
    errors.empty?
  end

  def rules
    @rules ||= Array(@data["chapters"]).flat_map { |chapter| Array(chapter["rules"]) }
  end

  private

  def validate_root
    REQUIRED_ROOT_FIELDS.each { |field| require_field(@data, field, "root") }
    errors << "root chapters must be an array" unless @data["chapters"].is_a?(Array)
  end

  def validate_chapters
    seen_codes = {}

    Array(@data["chapters"]).each_with_index do |chapter, chapter_index|
      context = "chapter index #{chapter_index}"
      REQUIRED_CHAPTER_FIELDS.each { |field| require_field(chapter, field, context) }
      validate_chapter_rules(chapter, seen_codes)
    end
  end

  def validate_chapter_rules(chapter, seen_codes)
    chapter_number = chapter["chapter_number"]
    chapter_title = chapter["chapter_title"]

    unless chapter["rules"].is_a?(Array)
      errors << "chapter #{chapter_number} rules must be an array"
      return
    end

    if chapter["rules"].empty?
      errors << "chapter #{chapter_number} has no rules; omit chapters with no rules"
      return
    end

    chapter["rules"].each do |rule|
      code = rule["code"] || "(missing code)"
      context = "rule #{code}"

      REQUIRED_RULE_FIELDS.each { |field| require_field(rule, field, context) }
      validate_rule_identity(rule, chapter_number, chapter_title)
      validate_example(rule)

      if seen_codes[code]
        errors << "duplicate rule code #{code}"
      else
        seen_codes[code] = true
      end
    end
  end

  def validate_rule_identity(rule, chapter_number, chapter_title)
    code = rule["code"].to_s

    unless code.start_with?("#{chapter_number}.")
      errors << "rule #{code} does not match chapter #{chapter_number}"
    end

    if rule["chapter_number"] != chapter_number
      errors << "rule #{code} chapter_number does not match parent chapter"
    end

    if rule["chapter_title"] != chapter_title
      errors << "rule #{code} chapter_title does not match parent chapter"
    end

    %w[title rule why].each do |field|
      errors << "rule #{code} #{field} is empty" if rule[field].to_s.strip.empty?
    end
  end

  def validate_example(rule)
    code = rule["code"]
    example = rule["example"].to_s
    kind = rule["example_kind"].to_s

    unless ALLOWED_EXAMPLE_KINDS.include?(kind)
      errors << "rule #{code} has invalid example_kind #{kind.inspect}"
    end

    if example.strip.empty? && !kind.empty?
      errors << "rule #{code} has example_kind without example"
    elsif !example.strip.empty? && kind.empty?
      errors << "rule #{code} has example without example_kind"
    end
  end

  def validate_markdown
    rendered = MarkdownRenderer.new.render(@data)
    errors << "Markdown does not match rendered JSON output" unless @markdown == rendered
    errors << "Markdown contains Example kind" if @markdown.include?("Example kind:")

    fence_count = @markdown.scan(/^```/).size
    errors << "Markdown code fences are unbalanced" unless fence_count.even?

    heading_count = @markdown.scan(/^### /).size
    errors << "Markdown heading count #{heading_count} does not match rule count #{rules.size}" unless heading_count == rules.size
  end

  def require_field(hash, field, context)
    errors << "missing #{field.inspect} in #{context}" unless hash.is_a?(Hash) && hash.key?(field)
  end
end

class ValidateRulesCLI
  USAGE = "Usage: ruby scripts/validate_rules.rb RULES_JSON [RULES_MD]"

  def initialize(validator_class: RulesValidator)
    @validator_class = validator_class
  end

  def run(argv)
    json_path, markdown_path = parse_args(argv)
    validator = @validator_class.new(load_json(json_path), markdown: load_markdown(markdown_path)).validate

    print_summary(validator)
    return if validator.ok?

    warn_errors(validator)
    exit 1
  rescue JSON::ParserError, Errno::ENOENT, Errno::EACCES => e
    warn e.message
    exit 1
  end

  private

  def parse_args(argv)
    abort_with_usage("Expected 1 or 2 arguments, got #{argv.length}") unless (1..2).cover?(argv.length)

    json_path, markdown_path = argv
    abort_with_usage("Input JSON file does not exist: #{json_path}") unless File.file?(json_path)
    abort_with_usage("Markdown file does not exist: #{markdown_path}") if markdown_path && !File.file?(markdown_path)

    [json_path, markdown_path]
  end

  def load_json(path)
    JSON.parse(File.read(path))
  end

  def load_markdown(path)
    path ? File.read(path) : nil
  end

  def print_summary(validator)
    puts "rules=#{validator.rules.size}"
    puts "examples=#{validator.rules.count { |rule| !rule["example"].to_s.strip.empty? }}"
    puts "status=#{validator.ok? ? "ok" : "failed"}"
  end

  def warn_errors(validator)
    validator.errors.each { |error| warn "ERROR: #{error}" }
  end

  def abort_with_usage(message)
    warn message
    warn USAGE
    exit 1
  end
end

ValidateRulesCLI.new.run(ARGV) if $PROGRAM_NAME == __FILE__
