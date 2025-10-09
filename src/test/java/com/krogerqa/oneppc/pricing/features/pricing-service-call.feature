Feature: Pricing Service call

  Background:
    * configure ssl = true
    * def testUtility = Java.type('com.krogerqa.oneppc.utils.TestUtility')

  Scenario: Produce Pricing Service call and return pricing service response to interact with it in other feature files
    Given url pricing_service_host
    And header Content-Type = 'application/json'
    * def pricing_service_payload = __arg
    And request pricing_service_payload
    When method Post
    * testUtility.sleep(0.50)
    Then status 200
    * def responseData = response
    * def pricingResponse = { response: responseData }