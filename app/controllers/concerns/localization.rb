module Localization
  extend ActiveSupport::Concern

  included do
    around_action :switch_locale
  end

  private

    def switch_locale(&action)
      locale = Current.user&.locale.presence_in(I18n.available_locales.map(&:to_s))
      I18n.with_locale(locale || I18n.default_locale, &action)
    end
end
