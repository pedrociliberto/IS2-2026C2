Feature: Job Application
  In order to get a job
  As a candidate
  I want to apply to an offer

  Background:
  	Given only a "Web Programmer" offer exists in the offers list

  Rule: Must apply with first and last name, email and birth date
    @wip
    Scenario: Apply to job offer filling all required fields
      Given I access the offers list page
      When I apply as "John" "Doe" with email "jdoe@fi.uba.ar" born on "1970-01-01"
      Then I should receive a mail with offerer info