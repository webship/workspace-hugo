Feature: The Hugo plugin on the dashboard
  Once the plugin is activated and installed, the sites folders offer the Hugo builder, each
  AI folder lists the items of its kind the plugin ships, and Settings lists the plugin with its own
  page.

  # Settings lists every plugin that was added (/settings/plugins is the catalogue); the package and what the plugin
  # ships are on its own page.
  Scenario: Settings lists the plugin, and its own page names its package and what it ships
    Given I am on "/settings"
     Then I should see "Hugo"
     When I go to "/settings/plugin/hugo"
     Then I should see "@webship.co/workspace-hugo"
      And I should see "cmd-hugo-project.sh"
      And I should see "hugo-site-builder"

  Scenario: A sites folder offers the Hugo builder
    Given I am on "/dev"
     Then "option[value='cmd-hugo-project.sh']" should be attached

  # The AI folders are searched by name: with every plugin on, a folder lists more than one page of items.
  Scenario: The AI Agents folder lists the agents the plugin ships
    Given I am on "/ai-agents?q=hugo-"
     Then I should see "hugo-site-builder"
      And I should see "hugo-tester"

  Scenario: The AI Skills folder lists the skill the plugin ships
    Given I am on "/ai-skills?q=hugo-scenarios"
     Then I should see "hugo-scenarios"

  Scenario: The AI Commands folder lists the command the plugin ships
    Given I am on "/ai-commands?q=hugo-test"
     Then I should see "hugo-test"

  Scenario: The AI Prompts folder lists the prompt the plugin ships
    Given I am on "/ai-prompts?q=hugo-build-and-test"
     Then I should see "hugo-build-and-test"
