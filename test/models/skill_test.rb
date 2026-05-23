require "test_helper"

class SkillTest < ActiveSupport::TestCase
  test "skill requires name" do
    s = Skill.new(category: "Languages")
    assert_not s.save
    assert_includes s.errors[:name], "can't be blank"
  end

  test "skill requires category" do
    s = Skill.new(name: "French Basics")
    assert_not s.save
    assert_includes s.errors[:category], "can't be blank"
  end
end
