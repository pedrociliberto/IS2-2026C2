
Feature: Edit user profile
  In order to keep my account information up to date
  As a user
  I want to update my name and/or password

  Background:
    Given I am logged in as "John Doe" with password "Large_Passw0rd!1"
    And I am on the edit profile page

  Rule: Only the modified fields are updated

    @wip
    Scenario: EP1 - Update only the name
      When I update my profile with name "Kent Beck", password "" and confirmation ""
      Then I should see a profile updated confirmation message
      And I should be on the edit profile page
      And my name should be "Kent Beck"
      And I am able to log in with password "Large_Passw0rd!1"

    @wip
    Scenario: EP2 - Update only the password
      When I update my profile with name "John Doe", password "NewPassword12" and confirmation "NewPassword12"
      Then I should see a profile updated confirmation message
      And I should be on the login page
      And my name should be "John Doe"
      And I am able to log in with password "NewPassword12"

    @wip
    Scenario: EP3 - Update name and password
      When I update my profile with name "Kent Beck", password "NewPassword12" and confirmation "NewPassword12"
      Then I should see a profile updated confirmation message
      And I should be on the login page
      And my name should be "Kent Beck"
      And I am able to log in with password "NewPassword12"

    @wip
    Scenario: EP4 - Submit without changes
      When I update my profile with name "John Doe", password "" and confirmation ""
      Then I should see a profile updated confirmation message
      And I should be on the edit profile page
      And my name should be "John Doe"
      And I am able to log in with password "Large_Passw0rd!1"

  Rule: Name cannot be empty

    @wip
    Scenario: EP5 - Name is empty
      When I update my profile with name "", password "" and confirmation ""
      Then I should see an error message indicating the name cannot be empty
      And my profile should remain unchanged

  Rule: Password must be confirmed

    @wip
    Scenario: EP6 - Password confirmation does not match
      When I update my profile with name "John Doe", password "NewPassword12" and confirmation "OtherPassword12"
      Then I should see an error message indicating the passwords do not match
      And my profile should remain unchanged

  Rule: A failed update keeps the previous state

    @wip
    Scenario: EP7 - Valid name with invalid password does not update the name
      When I update my profile with name "KentBeck", password "Pass12" and confirmation "Pass12"
      Then I should see an error message indicating the password is not strong enough
      And my profile should remain unchanged

    @wip
    Scenario: EP8 - Form shows the previous data after a failed update
      When I update my profile with name "", password "NewPassword12" and confirmation "NewPassword12"
      Then I should see the name field with "John Doe"
      And I should see the email field with "johndoe@example.com"
      And the password fields should be empty