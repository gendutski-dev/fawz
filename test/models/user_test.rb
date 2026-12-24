require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "downcases and strips email_address" do
    user = User.new(
      mosque:        mosques(:one),
      name:          "Officer One",
      email_address: " DOWNCASED@EXAMPLE.COM ",
      role:          :officer
    )
    assert_equal("downcased@example.com", user.email_address)
  end
end
