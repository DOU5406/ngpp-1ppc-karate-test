Feature: Store Price full load event

  Background:
    * configure ssl = true
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def current_timestamp = parser.getTimestamp()

  Scenario: Produce upsert_price_info event in desp
    Given url desp_producer_host + 'publish/StorePriceFullLoadEvent'
    And header Content-Type = 'application/json'
    * def upsert_price_info_payload = __arg
    * set upsert_price_info_payload.eventHeader.time = current_timestamp
    And request upsert_price_info_payload
    When method Post
    Then status 200