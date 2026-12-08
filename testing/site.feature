@site
Feature: The built site
  As the owner of the site
  I want its build served and complete
  So that a build that came out broken is caught before anything else is tested

  # Placed by the workspace's testing setup as a starting point: it is yours to change. The site is static: it has no
  # accounts, so no scenario logs in. The suite runs against the build that is served at the address of the project;
  # build again after a change (cmd-tools-hugo-cli.sh <project> --build). It passes on a site built with
  # --install --sample-content.

  Scenario: The posts and their pages of results
    Given I am on the homepage
    Then the main menu should list "Posts", "Tags" and "About"
    When I open the main menu item "Posts"
    Then the list should be on page 1 of 3
    And the list should not show "Draft post"

  Scenario: The feed and the sitemap list what is published
    Then the RSS feed should be valid
    And the RSS feed should list "First post"
    And the sitemap should list "/posts/first-post/"
    And the page "/posts/draft-post/" should not be published

  @js-off
  Scenario: A missing page shows the site's not-found page
    Then the missing page "/no-such-page/" should show the site's not-found page
