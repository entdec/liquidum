# frozen_string_literal: true

# Calls a view helper, or a route's helper:
#
# == Basic usage:
#    {%helper 'user_index_path'%}
#    {%helper 'number_to_currency' amount%}
#
# == Advanced usage:
#    {%helper 'user_index_path' user%}
#    {%helper 'new_accounts_url' host='www.example.com'%}
#
# A template's text may be someone else's to write than the app's, so only
# these: a route's _path or _url helper, and the view helpers in
# Liquidum.config.helpers (formatting ones by default), from the controller
# in the "controller" register. Any other name is a Liquid::ArgumentError,
# never a method of the tag, the view or Object (instance_eval, send).
class HelperTag < LiquidumTag
  def render(context)
    super

    name = argv1.to_s
    helper_args = sargs
    helper_args = helper_args.concat([attr_args]) if attr_args.present?

    if route_helper?(name)
      Rails.application.routes.url_helpers.public_send(name, *helper_args)
    elsif Liquidum.config.helpers.map(&:to_s).include?(name)
      controller = context.registers['controller']
      raise Liquid::ArgumentError, "helper #{name} needs a controller" unless controller

      controller.helpers.public_send(name, *helper_args)
    else
      raise Liquid::ArgumentError, "unknown helper #{name}"
    end
  end

  private

  def route_helper?(name)
    name.match?(/\A\w+_(path|url)\z/) && Rails.application.routes.named_routes.route_defined?(name)
  end
end

Liquid::Environment.default.register_tag('helper', HelperTag)
