Feature: Messages on a request
  As a student or a member of facility staff
  So that we can sort out the details of an issue
  I want to send messages on a request and see them in its history

Background: a request is waiting in the library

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

Scenario: the dispatcher asks a question and the student answers
  Given I am logged in as "Lily"
  When I send the message "Which table is it exactly?" on "Flickering light"
  Then I should see "Message sent."
  When I log out
  And I log in as "Amy"
  And I send the message "Table 12 on the second floor" on "Flickering light"
  Then I should see "Which table is it exactly?" before "Table 12 on the second floor" in the history

Scenario: the student adds more details on their own
  Given I am logged in as "Amy"
  When I send the message "It is getting worse in the evening" on "Flickering light"
  Then I should see "It is getting worse in the evening"

Scenario: the assigned technician joins the conversation
  Given "Flickering light" is assigned to "Ken"
  And I am logged in as "Ken"
  When I send the message "I will come at 3 pm" on "Flickering light"
  Then I should see "I will come at 3 pm"

Scenario: an empty message is rejected
  Given I am logged in as "Amy"
  When I send the message "" on "Flickering light"
  Then I should see "Body can't be blank"