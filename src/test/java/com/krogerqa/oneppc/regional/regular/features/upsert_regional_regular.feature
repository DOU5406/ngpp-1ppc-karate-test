Feature: upsert_regional_regular event

  Background:
    * configure ssl = true
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def current_timestamp = parser.getTimestamp()

  Scenario: Produce upsert_price_info event in desp
    Given url desp_producer_host + 'publish/RegionalRegularPriceUpdateEvent'
    And header Content-Type = 'application/json'
    * def regional_regular_payload = __arg
    * set regional_regular_payload.eventHeader.time = current_timestamp
    And request regional_regular_payload
    When method Post
    Then status 200