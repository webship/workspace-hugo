---
name: hugo-scenarios
description: Write and run webship-js scenarios for a Hugo site of the Webship Workspace with the Hugo step pack (`@webship-js/hugo-steps`) — the phrases of the pack by area (the main menu, lists and their pages of results, tags and categories, languages and the switcher, old addresses, what is published, shortcode output, the not-found page, the feed, the sitemap and the robots file), what the sample content holds, and the workspace command that runs them in the site's container against the build. Use when asked to "write a scenario for this Hugo site", "test the second page of the posts", "which step is there for the sitemap", "check that drafts are not published", or when a `.feature` file of a Hugo project is being written or fixed.
---

# hugo-scenarios

Scenarios for a site built with the Hugo plugin (`bash cmd-hugo-project.sh <site> --install --sample-content`) in a
container-based workspace (DDEV by default), written from the steps of
[`@webship-js/hugo-steps`](https://github.com/webship/hugo-steps) and run by the workspace's own command
(`bash cmd-tools-testing.sh <site> --run`). It comes with the Hugo plugin (`@webship.co/workspace-hugo`), like the
builder (`cmd-hugo-project.sh`), the tool (`cmd-tools-hugo-cli.sh`) and the agents `hugo-site-builder` and
`hugo-tester`. Every phrase below exists in the pack or in webship-js; a scenario names no platform.

## No accounts

A generated site is static: no scenario signs in, and a suite only reads the site.

## The phrases, by area

| Area | Steps |
| --- | --- |
| Menu | `I open the main menu item "Posts"`, `the main menu should list "Posts", "Tags" and "About"` |
| Lists | `the list should show "…" and "…"` (`should not show`), `the list should show 2 pages`, `I go to page 2 of the list`, `the list should be on page 2 of 3` |
| Taxonomies | `the page should be tagged "Testing" and "Release"`, `the page should be in the category "News"`, `I open the tag "Release"`, `I open the category "Guides"` |
| Languages | `I switch the language to "fr"`, `the page should be offered in "fr"` (`should not be offered`), webship-js's `the page language should be "fr"` |
| Publishing | `the page "/posts/draft-post/" should not be published` (`should be published`), `the old address "/old/second-post/" should lead to "/posts/second-post/"` |
| Shortcodes | `the page should show the figure "The sample figure"`, `the page should show highlighted code` |
| Not found | `the missing page "/no-such-page/" should show the site's not-found page`, `the 404 page should be available` |
| Feeds | `the RSS feed should be valid` (`at "/fr/index.xml"`), `the RSS feed should list "…"` (`should not list`), `the sitemap should list "…"` (`should not list`), `the robots file should allow crawling`, `the robots file should point to the sitemap` |

## Every phrase, in a scenario

```gherkin
Feature: The test site, end to end
  Scenario: Menu, lists, taxonomies
    Given I am on the homepage
    Then the main menu should list "Posts", "Tags" and "About"
    When I open the main menu item "Posts"
    Then the list should show 2 pages
    And the list should be on page 1 of 3
    When I go to page 3 of the list
    Then the list should be on page 3 of 3
    And the list should show "Second post" and "First post"
    Given I am on "/posts/second-post/"
    Then the page should be tagged "Testing" and "Release"
    And the page should be in the category "News"
    When I open the category "News"
    Then the list should show "Fifth post" and "Second post"

  Scenario: Languages and old addresses
    Given I am on "/posts/first-post/"
    Then the page should be offered in "fr"
    When I switch the language to "fr"
    Then the page language should be "fr"
    And I should see "Premier article"
    And the old address "/old/second-post/" should lead to "/posts/second-post/"

  Scenario: What is published, and what a crawler reads
    Then the page "/about/" should be published
    And the page "/posts/future-post/" should not be published
    And the RSS feed at "/fr/index.xml" should list "Premier article"
    And the RSS feed at "/tags/release/index.xml" should be valid
    And the sitemap should list "/about/"
    And the robots file should point to the sitemap
    And the 404 page should be available

  Scenario: Shortcodes
    Given I am on "/posts/shortcodes/"
    Then the page should show the figure "The sample figure"
    And the page should show highlighted code
```

## The sample content

`--sample-content` puts the step pack's test site in the site: seven posts, five published (First to Fifth post and
"Shortcodes"), a draft and one dated in the future; two a page, newest first (three pages of results); tags Testing
and Release, categories News and Guides; an English and a French side ("Premier article", "À propos"); the old
address `/old/second-post/`; a figure "The sample figure" and highlighted code on `/posts/shortcodes/`.

## Traps found on a real site

- An old address sends the browser to the absolute address of the build: the site must be built for the address it
  is served at (the builder does).
- A site in several languages has a sitemap index; the sitemap steps follow it.
- A page offers only the languages it has a translation in.
- The menu's items are per language (the French side has "Articles" and "À propos").
- A missing page is answered with the site's own 404 page and the status 404: give its scenario `@js-off` (the
  browser logs the 404).

## Whole features

`examples/` holds three features that pass on a site built with `--install --sample-content`: the menu and the lists
(`examples/menus-and-lists.feature`), the feed, the sitemap and the robots file (`examples/feeds.feature`), and what is
published (`examples/publishing.feature`).

## The book

For any automated functional testing in this work (a Gherkin feature, a step definition, choosing a
step, a test run and its failures), read the book *Automated Functional Testing Recipes* first.

- **Where.** Use the first that exists: `.claude/automated-functional-testing-recipes/` in the project,
  `~/.claude/automated-functional-testing-recipes/` (installed by webship/webship-js-ai-agent,
  webship/webship-js-skills or webship/ai-agents), or
  https://github.com/webship/webship-js-ai-agent/tree/2.0.x/automated-functional-testing-recipes
- **How.** Its `README.md` first, then the chapter that matches the task (one file per chapter,
  named by its subject), not the single complete file.
- **Which wins.** The installed webship-js package and the step pack are the source of truth for
  step phrasing. When they differ from the book, follow them and say so.
- **For Hugo.** Start with `ch05-navigation-recipes.md` (pages, links and menus),
  `ch41-xml-yaml-testing.md` (the sitemap and the feed),
  `ch33-complete-step-definition-reference.md` (every built-in step) and `ch21-when-tests-go-bad.md`
  (flaky, brittle and slow scenarios).
