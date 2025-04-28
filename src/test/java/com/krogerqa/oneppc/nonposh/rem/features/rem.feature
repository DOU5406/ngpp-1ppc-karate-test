Feature: Pricing Service call

  Background:
    * configure ssl = true

  Scenario: Produce epc call
    Given url non_posh_host + 'facility/subscriber'
    And header Content-Type = 'application/json'
    * def rem_payload = __arg
    And request rem_payload
    When method Post
    Then status 200

