require "test_helper"

class I18nTest < ActiveSupport::TestCase
  setup { @i18n = I18n::Tasks::BaseTask.new }

  test "no translation keys are lost" do
    missing = @i18n.missing_keys
    assert_empty missing, "Lost key:\n#{missing.inspect}"
  end

  test "no unused translation keys" do
    unused = @i18n.unused_keys
    assert_empty unused, "Unused key:\n#{unused.inspect}"
  end

  test "normalized locale file" do
    not_normalized = @i18n.non_normalized_paths
    assert_empty not_normalized, "Run: bundle exec i18n-tasks normalize\n#{not_normalized.join("\n")}"
  end
end
