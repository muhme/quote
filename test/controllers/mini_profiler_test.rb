require 'test_helper'

# In production the rack-mini-profiler badge must only be shown to super admins. In development and
# test it is shown to everybody, therefore the profiler is configured here as in production.
class MiniProfilerTest < ActionDispatch::IntegrationTest
  INITIALIZER = Rails.root.join('config', 'initializers', 'rack_mini_profiler.rb').to_s.freeze

  setup do
    load_initializer_as 'production'
  end

  teardown do
    load_initializer_as 'test'
  end

  test "production uses allow_authorized" do
    assert_equal :allow_authorized, Rack::MiniProfiler.config.authorization_mode
  end

  test "no badge without user" do
    assert_no_badge
  end

  test "no badge for simple user" do
    login :first_user
    assert_logged_in
    assert_no_badge
  end

  test "no badge for admin user" do
    login :admin_user
    assert_logged_in
    assert_no_badge
  end

  # also verifies that the badge is detected at all
  test "badge for super admin only until logout" do
    login :super_admin
    assert_logged_in
    get root_url # first authorized request sets the profiler cookie, badge is shown from the next one
    get root_url
    assert_response :success
    assert_select 'script#mini-profiler', 1

    # profiler cookie still exists, but must not be sufficient
    get '/logout'
    assert_no_badge
  end

  private

  # run the real initializer with the given Rails environment
  def load_initializer_as(env)
    original_env = Rails.env
    Rails.env = env
    load INITIALIZER
  ensure
    Rails.env = original_env
  end

  def assert_logged_in
    assert_not_nil session['user_credentials'], 'login failed'
  end

  # check more than one request, as the badge is not shown before the second one
  def assert_no_badge
    3.times do
      get root_url
      assert_response :success
      assert_select 'script#mini-profiler', 0
    end
  end
end
