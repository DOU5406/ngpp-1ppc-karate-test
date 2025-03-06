Feature: LINKED_OFFER_DELETE_DETAILS request

  Background:
    * configure ssl = true
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def current_timestamp = parser.getTimestamp()

  Scenario: Produce upsert_price_info event in desp
    Given url desp_producer_host + 'publish/LinkedOfferDetailsDeleteEvent'
    And header Content-Type = 'application/json'
    * def linked_offer_delete_payload =
    """
    {
      "eventHeader": {
        "id": "1d7dc4da-130c-4997-ba66-e2b54739de6c",
        "time": 1739456133723,
        "type": "LINKED_OFFER_DELETE_DETAILS",
        "source": "POSH"
      },
      "cpurKma": "#(division_id)",
      "cpurDiv": "#(division_id)",
      "cpurCoupon": "#(linked_offer_cd)",
    }
    """
    * set linked_offer_delete_payload.eventHeader.time = current_timestamp
    And request linked_offer_delete_payload
    When method Post
    Then status 200