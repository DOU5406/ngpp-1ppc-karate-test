Feature: Pricing Service call

  Background:
    * configure ssl = true
    * configure retry = { count: 3, interval: 500 }

  Scenario: Produce Pricing Service call and return pricing service response to interact with it in other feature files
    Given url pricing_service_host
    And header Content-Type = 'application/json'
    * def pricing_service_payload = __arg
    And request pricing_service_payload
    And retry until responseStatus == 200
    When method Post
    Then status 200
    * def responseData = response
    * def pricingResponse = { response: responseData }