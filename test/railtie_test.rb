require 'test_helper'

class RailtieTest < ActiveSupport::TestCase
  setup do
    @exceptions_app = Rails.application.config.exceptions_app
    @env = Rack::MockRequest.env_for("/users/1", "PATH_INFO" => "/500")
  end

  teardown do
    Object.send(:remove_const, :ExceptionsApp) if @defined_here
  end

  test 'does not swallow a NoMethodError raised inside the host ExceptionsApp' do
    define_exceptions_app { nil.undefined_method_in_host_app }

    error = assert_raises(NoMethodError) { @exceptions_app.call(@env) }
    assert_equal :undefined_method_in_host_app, error.name
  end

  test 'does not swallow a NameError for another constant raised inside the host ExceptionsApp' do
    define_exceptions_app { UndefinedConstantInHostApp }

    error = assert_raises(NameError) { @exceptions_app.call(@env) }
    assert_equal :UndefinedConstantInHostApp, error.name
  end

  private

  def define_exceptions_app(&block)
    skip "ExceptionsApp is already defined" if defined?(::ExceptionsApp)

    klass = Class.new
    klass.define_singleton_method(:call) { |_env| block.call }
    Object.const_set(:ExceptionsApp, klass)
    @defined_here = true
  end
end if !ENV["CUSTOM_EXCEPTIONS_APP"]
