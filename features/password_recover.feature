Feature: Recover Password
  In order to recover my password
  As a user
  I want to receive a password recovery email

  Background:
    Given I register with email "user@example.com" and password "LongPassword12"
    And I access the recover password page
    
  Rule: Must not disclose whether the email address is registered
    @wip
    Scenario: RP1 - User provides a registered email address
      When I submit the password recovery form with email "user@example.com"
      Then I should see a message indicating that a recovery email has been sent only if the email address matches an active account
    @wip
    Scenario: RP2 - User provides an unregistered email address
      When I submit the password recovery form with email "nonexistent@example.com"
      Then I should see a message indicating that a recovery email has been sent only if the email address matches an active account

  Rule: Must receive a recovery email with a temporary new password
    @wip
    Scenario: RP3 - User receives a recovery email with a temporary new password
      Given the generated temporary password will be "TemporaryPassword12"
      When I submit the password recovery form with email "user@example.com"
      Then I should receive an email containing:
        | Important | This new password should be temporary. It's recommended to change it as soon as possible. |
        | Password  | TemporaryPassword12                                                                       |

  Rule: Must be able to log in with the temporary new password
    @wip
    Scenario: RP4 - User can log in with the temporary new password
      Given the generated temporary password will be "TemporaryPassword12"
      And I submit the password recovery form with email "user@example.com"
      When I log in with the temporary new password
      Then I should see a successful login message
    @wip
    Scenario: RP5 - User cannot log in with the old password
      Given I submit the password recovery form with email "user@example.com"
      When I log in with the old password "LongPassword12"
      Then I should see an error message indicating the password is incorrect