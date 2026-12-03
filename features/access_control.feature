Feature: Show requests only to the right people
  As a member of facility staff
  So that requests stay with the people who handle them
  I want each person to see only the requests that concern them

Background: two facilities have requests

  Given the following facilities exist:
  | name                |
  | University Library  |
  | Shaw College Hostel |

  And the following users exist:
  | name  | role       | specialty  | facility            |
  | Lily  | dispatcher |            | University Library  |
  | Ken   | technician | electrical | University Library  |
  | Henry | dispatcher |            | Shaw College Hostel |
  | Amy   | reporter   |            |                     |
  | Ben   | reporter   |            |                     |

  And the following requests exist:
  | title            | reporter | facility            |
  | Flickering light | Amy      | University Library  |
  | Broken socket    | Amy      | University Library  |
  | Leaking tap      | Ben      | Shaw College Hostel |

  And "Flickering light" is assigned to "Ken"

Scenario: a dispatcher sees every request of their own facility only
  Given I am logged in as "Lily"
  When I go to the requests page
  Then I should see "Flickering light"
  And I should see "Broken socket"
  And I should not see "Leaking tap"

Scenario: a technician only sees requests assigned to them
  Given I am logged in as "Ken"
  When I go to the requests page
  Then I should see "Flickering light"
  And I should not see "Broken socket"

Scenario: a technician cannot open an unassigned request by URL
  Given I am logged in as "Ken"
  When I go to the page for "Broken socket"
  Then I should see "Request not found."

Scenario: a dispatcher cannot open another facility's request by URL
  Given I am logged in as "Henry"
  When I go to the page for "Flickering light"
  Then I should see "Request not found."

Scenario: students only see their own requests
  Given I am logged in as "Ben"
  When I go to the requests page
  Then I should see "Leaking tap"
  And I should not see "Flickering light"