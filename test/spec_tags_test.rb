# frozen_string_literal: true

require "test_helper"

# Every `@spec openspec/...` tag in the code and the tests names a spec file that exists and, after `#`, a requirement
# or scenario heading in it (story #228, hydra ADR-146 Decision 15). A tag that points nowhere is worse than none.
class SpecTagsTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)
  TAG = %r{@spec\s+(openspec/[^\s#)`]+\.md)(?:#([\w-]+))?}

  # "### Requirement: The metrics are gauges in Prometheus' text format" -> "requirement-the-metrics-are-gauges-in-prometheus-text-format"
  def self.slug(heading)
    heading.strip.downcase.gsub(/[^\p{Alnum}\s-]/, "").gsub(/\s/, "-")
  end

  def sources
    Dir.glob(File.join(ROOT, "{app,lib,test}", "**", "*.{rb,erb,js}")).reject { |file| file.include?("/node_modules/") }
  end

  def test_every_spec_tag_resolves_to_a_file_and_a_heading
    broken = []
    sources.each do |file|
      File.read(file, encoding: "UTF-8").scan(TAG).each do |path, fragment|
        spec = File.join(ROOT, path)
        next broken << "#{file}: #{path} does not exist" unless File.file?(spec)
        next unless fragment

        slugs = File.read(spec, encoding: "UTF-8").scan(/^#+\s+(.+)$/).flatten.map { |heading| self.class.slug(heading) }
        broken << "#{file}: #{path}##{fragment} names no heading" unless slugs.include?(fragment)
      end
    end

    assert_empty broken, broken.join("\n")
  end

  def test_the_slug_follows_the_heading
    assert_equal "requirement-the-metrics-are-gauges-in-prometheus-text-format",
                 self.class.slug("Requirement: The metrics are gauges in Prometheus' text format")
    assert_equal "scenario-a-healthy-report", self.class.slug("Scenario: A healthy report")
  end
end
