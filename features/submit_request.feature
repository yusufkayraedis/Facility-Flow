Feature: Submit a maintenance request
  As a student
  So that the right person can fix a broken facility
  I want to report an issue with its building, category and location

Background: a student is logged in

  Given the following facilities exist:
  | name               |
  | University Library |

  And the following users exist:
  | name | role     | specialty | facility |
  | Amy  | reporter |           |          |

  And I am logged in as "Amy"

Scenario: submit a valid request
  When I report "Broken desk" at "University Library" in the "furniture" category
  Then I should see "Request was submitted."
  And the request status should be "reported"
  And I should see "University Library"
  And I should see "Furniture"

Scenario: missing details are rejected
  When I report an issue without a title
  Then I should see "Title can't be blank"