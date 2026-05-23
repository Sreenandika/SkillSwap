require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "user requires full name" do
    u = User.new(username: "testuser", email: "test@example.com", password: "password")
    assert_not u.save
    assert_includes u.errors[:full_name], "can't be blank"
  end

  test "user requires username" do
    u = User.new(full_name: "Test User", email: "test@example.com", password: "password")
    assert_not u.save
    assert_includes u.errors[:username], "can't be blank"
  end

  test "username must be unique" do
    User.create!(full_name: "User One", username: "user_one", email: "one@example.com", password: "password")
    u2 = User.new(full_name: "User Two", username: "user_one", email: "two@example.com", password: "password")
    assert_not u2.save
    assert_includes u2.errors[:username], "has already been taken"
  end

  test "username format validation" do
    u = User.new(full_name: "Test User", username: "user-with-invalid-dash!", email: "test@example.com", password: "password")
    assert_not u.save
    assert_includes u.errors[:username], "only allows letters, numbers, and underscores"
  end

  test "profile completion calculation" do
    u = User.new(full_name: "Test User", username: "tester", email: "test@example.com", password: "password")
    # Base fields: full_name (+20), username (+20) -> 40%
    assert_equal 40, u.profile_completion_percentage
  end
end
