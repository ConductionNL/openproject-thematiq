# frozen_string_literal: true

require "test_helper"

# The unit tests, the syntax check, the development image and CI test one OpenProject, named once in
# .github/openproject-image (#220).
class OpenProjectImageTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)
  IMAGE_FILE = File.join(ROOT, ".github/openproject-image")
  PINNED = %r{\Aopenproject/openproject:\d+\.\d+\.\d+@sha256:\h{64}\z}
  # A literal OpenProject image reference, as a default would carry one.
  LITERAL = %r{openproject/openproject:\d}
  READERS = %w[bin/test bin/test-frontend bin/check-syntax].freeze

  def read(path) = File.read(File.join(ROOT, path))

  def image = File.read(IMAGE_FILE).strip

  def test_the_image_file_names_one_release_pinned_by_digest
    assert_match PINNED, image
    assert_equal 1, File.read(IMAGE_FILE).lines.size
  end

  def test_the_image_is_a_release_inside_the_declared_range
    release = image[/:(\d+\.\d+\.\d+)@/, 1]

    assert Gem::Requirement.new(gemspec.metadata["openproject_versions"]).satisfied_by?(Gem::Version.new(release)),
           "#{release} is outside #{gemspec.metadata['openproject_versions']}"
  end

  def test_every_bin_script_reads_the_image_file_and_has_no_default_of_its_own
    READERS.each do |path|
      script = read(path)

      assert_includes script, "$(cat .github/openproject-image)", path
      refute_match LITERAL, script, "#{path} names its own image"
    end
  end

  def test_the_dockerfile_takes_the_image_as_a_build_argument_without_a_default
    dockerfile = read("docker/Dockerfile")

    assert_match(/^ARG OPENPROJECT_IMAGE$/, dockerfile)
    assert_match(/^FROM \$\{OPENPROJECT_IMAGE\} AS plugin$/, dockerfile)
    refute_match LITERAL, dockerfile
  end

  def test_compose_and_ci_pass_the_image_file_on
    compose = read("docker/compose.yml")
    workflow = read(".github/workflows/test.yml")

    assert_equal 2, compose.scan('OPENPROJECT_IMAGE: "${OPENPROJECT_IMAGE:-}"').size
    refute_match LITERAL, compose
    assert_includes workflow, 'docker pull "$(cat .github/openproject-image)"'
    assert_includes workflow, 'OPENPROJECT_IMAGE="$(cat .github/openproject-image)" docker compose'
    refute_match LITERAL, workflow
  end

  def test_every_workflow_that_builds_the_image_passes_the_image_file
    Dir[File.join(ROOT, ".github/workflows/*.yml")].each do |path|
      File.read(path).each_line do |line|
        next unless line.include?("docker compose") && line.match?(/\b(build|up\b.*--build)/)

        assert_includes line, 'OPENPROJECT_IMAGE="$(cat .github/openproject-image)"', "#{File.basename(path)}: #{line.strip}"
      end
    end
  end

  def test_the_gemspec_declares_the_supported_range_and_edition
    assert_equal "~> 17.9.0", gemspec.metadata["openproject_versions"]
    assert_equal "community", gemspec.metadata["openproject_edition"]
  end

  private

  def gemspec
    @gemspec ||= Dir.chdir(ROOT) { Gem::Specification.load(File.join(ROOT, "openproject-thematiq.gemspec")) }
  end
end
