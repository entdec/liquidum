# frozen_string_literal: true

require 'test_helper'

class HelperTagTest < ActiveSupport::TestCase
  test 'allows to call helpers' do
    d = DummyObject.new('dummy')
    template_data = "{%helper content_tag 'p' 'Hello world'%}"

    template = Liquid::Template.parse(template_data)
    result = template.render({ 'dummy' => d }, registers: { 'controller' => ApplicationController.new })
    assert_equal '<p>Hello world</p>', result
  end

  test 'allows to call url helpers' do
    d = DummyObject.new('dummy')
    template_data = '{%helper new_accounts_path%}'

    template = Liquid::Template.parse(template_data)
    result = template.render({ 'dummy' => d }, registers: { 'controller' => ApplicationController.new })
    assert_equal '/accounts/new', result
  end

  test 'allows to call url helpers, with url' do
    d = DummyObject.new('dummy')
    template_data = "{%helper new_accounts_url host='www.example.com'%}"

    template = Liquid::Template.parse(template_data)
    result = template.render({ 'dummy' => d }, registers: { 'controller' => ApplicationController.new })
    assert_equal 'http://www.example.com/accounts/new', result
  end

  test 'allows to call url helpers, with url from variable' do
    d = DummyObject.new('dummy')
    template_data = '{%helper new_accounts_url host=host%}'

    template = Liquid::Template.parse(template_data)
    result = template.render({ 'dummy' => d, 'host' => 'www.example.com' }, registers: { 'controller' => ApplicationController.new })
    assert_equal 'http://www.example.com/accounts/new', result
  end

  test 'calls a configured view helper with its arguments' do
    template = Liquid::Template.parse('{%helper number_with_delimiter amount%}')
    result = template.render({ 'amount' => 1234567 }, registers: { 'controller' => ApplicationController.new })
    assert_equal '1,234,567', result
  end

  test "doesn't call a method of the tag, the view or Object" do
    %w[instance_eval send public_send system render controller instance_variable_get].each do |name|
      template = Liquid::Template.parse("{%helper #{name} 'RUBY_VERSION'%}")
      result = template.render({}, registers: { 'controller' => ApplicationController.new })
      assert_equal "Liquid error: unknown helper #{name}", result, name
    end
  end

  test "doesn't call a view helper that isn't configured" do
    template = Liquid::Template.parse("{%helper tag 'p'%}")
    assert_equal 'Liquid error: unknown helper tag', template.render({}, registers: { 'controller' => ApplicationController.new })
  end

  test 'calls a view helper a host adds' do
    helpers = Liquidum.config.helpers
    Liquidum.config.helpers = helpers + %w[tag]
    template = Liquid::Template.parse("{%helper tag 'br'%}")
    assert_equal '<br />', template.render({}, registers: { 'controller' => ApplicationController.new })
  ensure
    Liquidum.config.helpers = helpers
  end

  test 'a view helper needs a controller, a route helper not' do
    assert_equal 'Liquid error: helper content_tag needs a controller', Liquid::Template.parse("{%helper content_tag 'p' 'x'%}").render({})
    assert_equal '/accounts/new', Liquid::Template.parse('{%helper new_accounts_path%}').render({})
  end
end
