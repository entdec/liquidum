module Liquidum
  module Options
    module ClassMethods
      def option(name, default: nil, proc: false)
        attr_writer(name)
        schema[name] = {default: default, proc: proc}

        if schema[name][:proc]
          define_method(name) do |*params|
            value = instance_variable_get(:"@#{name}")
            instance_exec(*params, &value)
          end
        else
          define_method(name) do
            instance_variable_get(:"@#{name}")
          end
        end
      end

      def schema
        @schema ||= {}
      end
    end

    def set_defaults!
      self.class.schema.each do |name, options|
        instance_variable_set(:"@#{name}", options[:default])
      end
    end

    def self.included(cls)
      cls.extend(ClassMethods)
    end
  end

  class Configuration
    include Options

    option :logger, default: -> { Logger.new($stdout).tap { |l| l.level = Logger::INFO } }, proc: true
    option :liquidum_file_system, default: "Liquidum::LiquidumFileSystem"
    # The controller Liquidum's controllers inherit from, to decide who may
    # use them, e.g. "Admin::BaseController". Set it in an initializer.
    option :parent_controller, default: "::ApplicationController"
    # The scope of the `t` filter's keys that start with a dot, from the Liquid
    # context, e.g. ->(context) { context.registers["template"]&.translation_scope }
    option :translation_scope, default: ->(_context) {}, proc: true
    # The view helpers the helper tag may call (besides routes' _path and
    # _url): ones that format what they're given, not ones that render,
    # evaluate or read the request. A host adds its own:
    #   config.helpers += %w[status_badge]
    option :helpers, default: %w[
      content_tag link_to mail_to number_to_currency number_to_human number_to_human_size
      number_to_percentage number_to_phone number_with_delimiter number_with_precision
      pluralize truncate excerpt highlight word_wrap simple_format strip_tags
      time_ago_in_words distance_of_time_in_words
    ].freeze
    # The I18n backend the `t` filter translates with, from the Liquid context
    attr_writer :i18n_store

    def initialize
      @i18n_store = ->(_context) { I18n.backend }
      set_defaults!
    end

    def i18n_store(context, &block)
      old_i18n_backend = I18n.backend
      I18n.backend = instance_exec(context, &@i18n_store)
      yield
    ensure
      I18n.backend = old_i18n_backend
    end
  end

  module Configurable
    attr_writer :config

    def config
      @config ||= Configuration.new
    end

    def configure
      yield(config)
    end

    alias_method :setup, :configure

    def reset_config!
      @config = Configuration.new
    end
  end
end
