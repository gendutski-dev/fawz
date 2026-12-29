require "test_helper"

class RememberMeTest < ActionDispatch::IntegrationTest
  setup do
    mosque = Mosque.create!(name: "Masjid Uji")
    @user  = User.create!(
      mosque:        mosque,
      name:          "Petugas Uji",
      email_address: "ingat@example.com",
      password:      "rahasia-12345",
      role:          "officer",
      active:        true,
      locale:        "id"
    )
  end

  test "without a checkmark, the cookie has no expiration date" do
    sign_in
    assert_no_match(/expires=/i, session_cookie)
  end

  test "with the checkmark, cookies persist" do
    sign_in remember: "1"
    assert_match(/expires=/i, session_cookie)
  end

  private

    def sign_in(**extra)
      post login_path, params: { email_address: @user.email_address, password: "rahasia-12345", **extra }
    end

    def session_cookie
      Array(response.headers["Set-Cookie"]).join("\n").lines.grep(/\Asession_id=/).first
    end
end
