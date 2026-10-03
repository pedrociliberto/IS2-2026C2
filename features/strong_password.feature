Feature: Registration Strong Password
  In order to have a secure account
  As a user
  I want to register with a strong password

  Rule: Password must comply with all security requirements
  @wip
    Scenario: SP1 - Password complies with all requirements
      When I register with password "LongPassword12"
      Then I should see a successful registration message

  Rule: Password must be at least 10 characters long
  @wip
    Scenario: SP2 - Password is shorter than 10 characters
      When I register with password "Pass12"
      Then I should see an error message indicating the password is not strong enough
    
  Rule: Password must contain at least one uppercase letter
  @wip
    Scenario: SP3 - Password contains no uppercase letters
      When I register with password "longpassword12"
      Then I should see an error message indicating the password is not strong enough

  Rule: Password must contain at least one digit
  @wip
    Scenario: SP4 - Password contains no digits
      When I register with password "LongPassword"
      Then I should see an error message indicating the password is not strong enough
