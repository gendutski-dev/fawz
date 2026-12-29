class PasswordsMailer < ApplicationMailer
  def reset(user)
    @user  = user
    locale = user.locale.presence_in(I18n.available_locales.map(&:to_s)) || I18n.default_locale

    I18n.with_locale(locale) do
      mail to: user.email_address, subject: t("passwords_mailer.reset.subject")
    end
  end
end
