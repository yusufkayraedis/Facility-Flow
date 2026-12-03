Feature: Reopen a resolved request
  As a student
  So that staff look at an issue again if it was not really fixed
  I want to reopen my own resolved request

Background: a request has been resolved

  Given the following facilities exist:
  | name               |
  | University Library |

  And the following users exist:
  | name | role       | specialty  | facility           |
  | Lily | dispatcher |            | University Library |
  | Ken  | technician | electrical | University Library |
  | Amy  | reporter   |            |                    |

  And the following requests exist:
  | title            | reporter | facility           |
  | Flickering light | Amy      | University Library |

  And "Flickering light" was resolved by "Ken"

Scenario: the student reopens their resolved request
  Given I am logged in as "Amy"
  When I reopen "Flickering light"
  Then I should see "Request was reopened."
  And the request status should be "reopened"

Scenario: staff cannot reopen a request
  Given I am logged in as "Ken"
  When I go to the page for "Flickering light"
  Then I should not see a "Reopen request" button