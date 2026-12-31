require 'simplecov'
SimpleCov.start 'rails'
require File.expand_path('../../config/environment', __FILE__)
require 'rails/test_help'
require 'authlogic/test_case'

class ActiveSupport::TestCase
  # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
  fixtures :all

  setup do
    I18n.locale = :en
  end

  # do an authlogic login, usually with user entry from test fixtures
  def login(username)
    post user_sessions_url,
         :params => { :user_session => { :login => username, :password => (username.to_s + "_password") } }
  end

  def assert_noindex
    assert_equal "noindex", @response.headers["X-Robots-Tag"]
  end

  # doing first a redirect to /forbidden and gives second an 403 from there
  def assert_forbidden
    assert_response :redirect
    assert_noindex
    follow_redirect!
    assert_response :forbidden
    assert_noindex
  end

  # doing first a redirect to /not_found and gives second an 404 from there
  def assert_missing
    assert_response :redirect
    follow_redirect!
    assert_response :missing
  end

  # Gravatar may change the PNG encoding (metadata, compression) at any time, so compare the pixels
  # of the downloaded image with the uploaded original 'test/fixtures/files/test_gravatar.png'
  GRAVATAR_FIXTURE = Rails.root.join('test', 'fixtures', 'files', 'test_gravatar.png').freeze
  GRAVATAR_MAX_DISTORTION = 0.02 # root mean squared error, 0.0 is identical

  def assert_test_gravatar(blob)
    require 'rmagick'
    image = Magick::Image.from_blob(blob).first
    assert_equal 'PNG', image.format
    assert_equal [AVATAR_SIZE, AVATAR_SIZE], [image.columns, image.rows]
    _, distortion = image.compare_channel(Magick::Image.read(GRAVATAR_FIXTURE).first,
                                          Magick::RootMeanSquaredErrorMetric)
    assert distortion < GRAVATAR_MAX_DISTORTION, "Gravatar differs from test_gravatar.png by #{distortion}"
  end

  # test url/ is redirected to url
  def assert_trailing_slash(url)
    slashed_url = url + '/'
    get slashed_url
    assert_redirected_to url
  end
end
