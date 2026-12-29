require "test_helper"

class AuthenticationTest < ActionDispatch::IntegrationTest
  setup do
    mosque = Mosque.create!(name: "Masjid Uji")
    @user  = User.create!(
      mosque:        mosque,
      name:          "Petugas Uji",
      email_address: "uji@example.com",
      password:      "rahasia-12345",
      role:          "officer",
      active:        true,
      locale:        "id"
    )
  end

  test "guests are directed to the login page" do
    get root_path
    assert_redirected_to login_path
  end

  test "login successful" do
    sign_in
    assert_redirected_to root_path
    follow_redirect!
    assert_response :success
  end

  test "An incorrect password is rejected with a clear message." do
    sign_in password: "salah"
    assert_response :unprocessable_content
    assert_select "[role=alert]", I18n.t("sessions.create.invalid")
    assert_equal 0, Session.count
  end

  test "Inactive accounts cannot log in" do
    @user.update!(active: false)
    sign_in
    assert_response :unprocessable_content
  end

  test "deactivating an account terminates active sessions" do
    sign_in
    @user.update!(active: false)
    get root_path
    assert_redirected_to login_path
  end

  test "logout ends the session" do
    sign_in
    assert_difference "Session.count", -1 do
      delete logout_path
    end
    get root_path
    assert_redirected_to login_path
  end

  private

    def sign_in(password: "rahasia-12345")
      post login_path, params: { email_address: @user.email_address, password: password }
    end
end
