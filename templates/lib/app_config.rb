# Every setting the app reads from the environment, read once at boot and
# validated (config/initializers/app_config.rb). A bad or missing value stops
# the app with a message naming the variable. Lives in lib/, loaded with
# autoload_lib_once, because initializers cannot use reloadable constants.
# Each variable is described in docs/configuration.md and listed in .env.example.
class AppConfig
  class Error < StandardError; end

  attr_reader :greeting, :widget_limit, :upstream_token

  def self.current
    @current ||= new(ENV)
  end

  # Tests swap settings in and out with this.
  def self.current=(config)
    @current = config
  end

  def initialize(env)
    @env = env
    @greeting = optional('GREETING') || 'hello'
    @widget_limit = integer('WIDGET_LIMIT', 10, 1..1000)
    @upstream_token = required('UPSTREAM_TOKEN') # secrets have no default
  end

  private

  def required(name)
    optional(name) || raise(Error, "#{name} is required; see docs/configuration.md")
  end

  def optional(name)
    value = @env[name].to_s.strip
    value.empty? ? nil : value
  end

  def integer(name, default, range)
    text = optional(name)
    return default if text.nil?

    value = Integer(text, 10)
    raise ArgumentError unless range.cover?(value)

    value
  rescue ArgumentError
    raise Error, "#{name} must be a whole number from #{range.min} to #{range.max}, not #{text.inspect}"
  end
end
