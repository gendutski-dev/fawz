require "io/console"

if Rails.env.production? && !$stdin.tty?
  abort "Non-interactive seeding is prohibited in production."
end

puts "Seeding FAWZ data..."

# Interactive or default user setup
if $stdin.tty?
  prompts = {
    mosque: {
      mosque_name:    { prompt: "Mosque name [Demo Mosque]: ", default: "Demo Mosque" },
      mosque_address: { prompt: "Mosque address : ", default: nil }
    },
    admin:  {
      user_name:     { prompt: "Full Name [Admin Demo]: ", default: "Admin Demo" },
      user_email:    { prompt: "Email [admin@example.com]: ", default: "admin@example.com" },
      user_password: { prompt: "Password (not shown) [Password@123]: ", default: "Password@123", hidden: true }
    }
  }

  prompts.each do |key, value|
    puts "\n=============================================="
    puts "#{key.to_s.capitalize} Settings"
    puts "=============================================="

    value.each do |field, options|
      print options[:prompt]
      if options[:hidden]
        input = $stdin.noecho(&:gets).to_s.chomp.strip
      else
        input = $stdin.gets.to_s.chomp.strip
      end
      instance_variable_set("@#{field}", input.presence || options[:default])
    end
  end
  puts "\n"
else
  @mosque_name    = ENV.fetch("SEED_MOSQUE_NAME", "Demo Mosque")
  @mosque_address = nil
  @user_name      = ENV.fetch("SEED_ADMIN_NAME", "Admin Demo")
  @user_email     = ENV.fetch("SEED_ADMIN_EMAIL", "admin@example.com")
  @user_password  = ENV.fetch("SEED_ADMIN_PASSWORD", "Password@123")
end

ActiveRecord::Base.transaction do
  # Create or Update Mosque
  default_mosque         = Mosque.find_or_initialize_by(name: @mosque_name)
  default_mosque.address = @mosque_address
  default_mosque.save!

  # Create or Update User
  default_user          = User.find_or_initialize_by(email_address: @user_email)
  default_user.mosque   = default_mosque
  default_user.name     = @user_name
  default_user.password = @user_password
  default_user.role     = :admin
  default_user.save!
end
