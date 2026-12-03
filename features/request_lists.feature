Feature: Request lists for each role, with filters
  As a dispatcher, a technician or a student
  So that I can focus on the requests that need my attention
  I want my own view of the requests and filters to narrow them down

Background: two requests are waiting in the library

  Given the following facilities exist:
  | name               |
  | University Library |

  And the following users exist:
  | name | role       | specialty  | facility           |
  | Lily | dispatcher |            | University Library |
  | Ken  | technician | electrical | University Library |
  | Amy  | reporter   |            |                    |

  And the following requests exist:
  | title            | reporter | facility           | priority |
  | Flickering light | Amy      | University Library | low      |
  | Water leak       | Amy      | University Library | high     |

Scenario: new requests wait for the dispatcher
  Given I am logged in as "Lily"
  When I go to the requests page
  Then I should see "Dispatch queue"
  And I should see "Waiting for assignment (2)"

Scenario: an assigned request leaves the waiting list and reaches the technician
  Given "Water leak" is assigned to "Ken"
  When I log in as "Lily"
  Then I should see "Waiting for assignment (1)"
  When I log out
  And I log in as "Ken"
  Then I should see "My tasks"
  And I should see "Water leak"
  And I should not see "Flickering light"

Scenario: a student sees their own requests
  Given I am logged in as "Amy"
  When I go to the requests page
  Then I should see "My requests"
  And I should see "Report an issue"

Scenario: filter by priority
  Given I am logged in as "Lily"
  When I filter requests by priority "High"
  Then I should see "Water leak" in the request list
  And I should not see "Flickering light" in the request list

Scenario: filter by status
  Given "Water leak" is assigned to "Ken"
  And I am logged in as "Lily"
  When I filter requests by status "Assigned"
  Then I should see "Water leak" in the request list
  And I should not see "Flickering light" in the request list