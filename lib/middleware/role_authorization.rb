module Middleware
  class RoleAuthorization
    def initialize(app)
      @app = app
    end

    def call(env)
      request = ActionDispatch::Request.new(env)
      
      if request.session[:user_id]
        user = User.find_by(id: request.session[:user_id])
        if user && authorized?(user, request.path)
          @app.call(env)
        else
          [403, { "Content-Type" => "text/html" }, ["Access Denied"]]
        end
      else
        @app.call(env)
      end
    end

    private

    def authorized?(user, path)
      # Add your authorization rules here
      case user.role
      when "admin"
        true # Admins can access everything
      when "user"
        !path.start_with?("/admin") # Regular users can't access admin routes
      else
        false
      end
    end
  end
end