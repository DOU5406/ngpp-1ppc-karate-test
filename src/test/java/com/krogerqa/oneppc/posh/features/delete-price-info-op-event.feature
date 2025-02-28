Feature: Store Price Delete event

  Background:
    * configure ssl = true
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')

  Scenario: Produce delete_price_info event (on-prem)
    Given url support_metrics_producer_host + 'posProducer'
    And header Content-Type = 'application/json'
    * def delete_price_info_payload =
      """
      {
        "environment": "stage",
        "publisher": "XX",
        "timestamp": "2024-12-18T06:02:56.000+0000",
        "userId": "ETL",
        "guid": "667ad552-a9d4-44f2-91fc-e04fc1d5c662",
        "type": "DELETE_PRICE_INFO",
        "jsonPayload": {
            "upc": "#(upc)",
            "division": "#(division)",
            "store": "#(store)"
            }
      }
      """
    And request delete_price_info_payload
    When method Post
    Then status 200