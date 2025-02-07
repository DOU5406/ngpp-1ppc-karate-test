Feature: Pricing Service call

  Background:
    * configure ssl = true

  Scenario: Produce epc call
    Given url support_metrics_producer_host + 'epcProducer'
    And header Content-Type = 'application/json'
    * def epc_payload = __arg
    And request epc_payload
    When method Get
    Then status 200
    * def responseData = response
    * def pricingResponse = { response: responseData }
