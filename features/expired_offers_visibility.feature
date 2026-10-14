Feature: Only non-expired offers are visible
  In order to apply only to available jobs
  As a candidate
  I want to see only the offers that have not expired

  Background:
    Given I am logged in as job offerer
    And there is an offer with expiration date "2026-10-15"

  Rule: Only current offers are visible

    Scenario: VO1 - Offer is visible before its expiration date
      Given Today is "2026-10-14"
      When I access the offers list page
      Then I should see the offer in the offers list

    Scenario: VO2 - Offer is visible until the end of its expiration date
      Given Today is "2026-10-15"
      When I access the offers list page
      Then I should see the offer in the offers list

    
    Scenario: VO3 - Offer is not visible after its expiration date
      Given Today is "2026-10-16"
      When I access the offers list page
      Then I should not see the offer in the offers list
    
    @wip
    Scenario: VO5 - Expired offer is not shown in search results
      Given Today is "2026-10-16"
      When I search for the offer
      Then I should not see the offer in the offers list
    
  Rule: An expired offer is deactivated

    Scenario: VO4 - Expired offer is deactivated
      Given Today is "2026-10-16"
      When I access the offers list page
      Then the offer should be deactivated