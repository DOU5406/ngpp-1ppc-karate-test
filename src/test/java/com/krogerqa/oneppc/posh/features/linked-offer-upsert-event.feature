Feature: LINKED_OFFER_UPSERT_DETAILS request

  Background:
* configure ssl = true
* def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
* def current_timestamp = parser.getTimestamp()

Scenario: Produce upsert_price_info event in desp
Given url desp_producer_host + 'publish/LinkedOfferDetailsUpsertEvent'
And header Content-Type = 'application/json'
  * def linked_offer_upsert_payload = __arg
  * set linked_offer_upsert_payload.eventHeader.time = current_timestamp
And request linked_offer_upsert_payload
When method Post
Then status 200