Feature: Log in
  As a student or a member of facility staff
  So that I can use FacilityFlow with the right permissions
  I want to log in with my email and password

Background: users have been added to the database

  Given the following facilities exist:
  | name               |
  | University Library |

  And the following users exist:
  | name | role       | specialty | facility           |
  | Amy  | reporter   |           |                    |
  | Lily | dispatcher |           | University Library |

Scenario: a student logs in
  When I log in as "Amy"
  Then I should see "Logged in as Amy (reporter)"

Scenario: a dispatcher logs in
  When I log in as "Lily"
  Then I should see "Logged in as Lily (dispatcher, University Library)"

Scenario: log in with a wrong password
  When I log in as "Amy" with password "wrong"
  Then I should see "Invalid email or password."
  And I should not see "Logged in as Amy"

Scenario: visitors have to log in first
  When I go to the requests page
  Then I should be on the login page

Scenario: log out
  Given I am logged in as "Amy"
  When I log out
  Then I should see "You have been logged out."
  And I should be on the login page