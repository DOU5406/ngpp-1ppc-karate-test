Feature: emergency price change event

  Background:
    * configure ssl = true
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def current_timestamp = parser.getTimestamp()


  Scenario: Produce emergency_price_change event in desp

    Given url epc_producer_host + 'epcProducer'
    And header Content-Type = 'application/json'
    * def epc_payload = __arg
#    * set upsert_price_info_payload.eventHeader.time = current_timestamp
    And request epc_payload
    When method Post
    Then status 200
    * def epcFlag = 1;