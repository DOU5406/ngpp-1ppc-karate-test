Feature: Store Price Delete event

  Background:
    * configure ssl = true
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def current_timestamp = parser.getTimestamp()

  Scenario: Produce delete_price_info event in desp
    Given url desp_producer_host + 'publish/StorePriceDeleteEvent'
    And header Content-Type = 'application/json'
    * def delete_price_info_payload =
      """
      {
        "eventHeader": {
          "id": "94394b8d-d0a2-4348-9e79-45e68e860410",
          "time": 1718820084097,
          "type": "DELETE_PRICE_INFO",
          "source": "Store Price Delivery"
        },
        "upc": "#(upc)",
        "division": "#(division)",
        "store": "#(store)"
      }
      """
    * set delete_price_info_payload.eventHeader.time = current_timestamp
    And request delete_price_info_payload
    When method Post
    Then status 200