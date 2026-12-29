class Current < ActiveSupport::CurrentAttributes
  attribute :session

  def user = session&.user
  def mosque = user&.mosque
end
