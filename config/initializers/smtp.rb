if ENV["SMTP_ADDRESS"].present? && !Rails.env.test?
  ActiveSupport.on_load(:action_mailer) do
    encryption = ENV["SMTP_ENCRYPTION"]

    self.delivery_method       = :smtp
    self.raise_delivery_errors = true
    self.smtp_settings         = {
      address:         ENV.fetch("SMTP_ADDRESS"),
      port:            Integer(ENV.fetch("SMTP_PORT")),
      domain:          ENV["SMTP_DOMAIN"],
      user_name:       ENV["SMTP_USERNAME"],
      password:        ENV["SMTP_PASSWORD"],
      authentication:  ENV["SMTP_AUTHENTICATION"].presence || "plain",
      tls:             encryption == "ssl",
      enable_starttls: encryption == "starttls"
    }
  end
end
