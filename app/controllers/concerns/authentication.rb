module Authentication
  extend ActiveSupport::Concern

  SESSION_LIFETIME = 30.days

  included do
    before_action :require_authentication
    helper_method :authenticated?
  end

  class_methods do
    def allow_unauthenticated_access(**options)
      skip_before_action :require_authentication, **options
    end
  end

  private

    def authenticated? = resume_session.present?

    def require_authentication
      resume_session || request_authentication
    end

    def resume_session
      Current.session ||= find_session
    end

    # Inactive accounts and expired sessions are immediately rejected at the server.
    def find_session
      id = cookies.signed[:session_id]
      return unless id

      Session.joins(:user)
        .where(users: { active: true })
        .where(created_at: SESSION_LIFETIME.ago..)
        .find_by(id: id)
    end

    def request_authentication
      # Only GET requests are stored as the destination after login.
      session[:return_to] = request.fullpath if request.request_method == "GET"
      redirect_to login_path
    end

    def start_new_session_for(user, remember: false)
      return_to = session[:return_to]
      reset_session

      Current.session             = user.sessions.create!(user_agent: request.user_agent, ip_address: request.remote_ip)
      cookies.signed[:session_id] = {
        value:     Current.session.id,
        # Without an expiration, a cookie is lost when the browser session ends.
        expires:   (SESSION_LIFETIME if remember),
        httponly:  true,
        same_site: :lax,
        secure:    Rails.env.production?
      }

      return_to || root_path
    end

    def terminate_session
      Current.session.destroy
      cookies.delete(:session_id)
      reset_session
    end
end
