Feature: spa-modernization event

  Background:
    * configure ssl = true

  Scenario: Produce spa_net_value_create event in desp
    Given url desp_producer_host + 'publish/UpdatePriceAttributes'
    And header Content-Type = 'application/json'
    * def spa_net_value_payload = __arg
    And request spa_net_value_payload
    When method Post
    Then status 200