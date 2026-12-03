Feature: Assign and resolve a maintenance request
  As a dispatcher and as a technician
  So that each issue reaches the right person and gets fixed
  I want requests to be assigned to a technician, who resolves them with a note

Background: a request is waiting in the library

  Given the following facilities exist:
  | name               |
  | University Library |

  And the following users exist:
  | name | role       | specialty  | facility           |
  | Lily | dispatcher |            | University Library |
  | Ken  | technician | electrical | University Library |
  | Mei  | technician | plumbing   | University Library |
  | Amy  | reporter   |            |                    |

  And the following requests exist:
  | title            | reporter | facility           | category   |
  | Flickering light | Amy      | University Library | electrical |

Scenario: the dispatcher assigns a request to a technician
  Given I am logged in as "Lily"
  When I assign "Flickering light" to "Ken"
  Then I should see "Request was assigned to Ken."
  And the request status should be "assigned"

Scenario: the assigned technician resolves the request with a note
  Given "Flickering light" is assigned to "Ken"
  And I am logged in as "Ken"
  When I resolve "Flickering light" with the note "Replaced the bulb"
  Then I should see "Request was marked as resolved."
  And the request status should be "resolved"
  And I should see "Replaced the bulb"

Scenario: a resolution note is required
  Given "Flickering light" is assigned to "Ken"
  And I am logged in as "Ken"
  When I resolve "Flickering light" with the note ""
  Then I should see "Resolution note can't be blank"
  And the request status should be "assigned"