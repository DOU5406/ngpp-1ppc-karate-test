Feature: spa flow
  Background:
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def testUtility = Java.type('com.krogerqa.oneppc.utils.TestUtility')
    * configure ssl = true
    * def cassandra_utility = Java.type('com.krogerqa.oneppc.utils.CassandraUtility')
    * def cassandra_session = cassandra_utility.getCassandraSession( cassandra_db_host, 9042, cassandra_db_name,  cassandra_db_user,  cassandra_db_password )
    * def Json_Assert = Java.type('com.krogerqa.karatecentral.utilities.jsonXAssert')
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def testUtility = Java.type('com.krogerqa.oneppc.utils.TestUtility')
    * configure retry = { count: 3, interval: 500 }
    * def posh_feature_path = 'classpath:/com/krogerqa/oneppc/posh/features/'
    * def pricing_feature_path = 'classpath:/com/krogerqa/oneppc/pricing/features/'

  @smoke @regression1
  Scenario: Validate pricing via SPA flow when operator_id is empty string

    * table events
      | event                     | upc             | regularPrice  | promoPrice    | promoNFor     | maxCpnQty     | cpnNo         | referencePriceAmt | loyaltyFlag   | labelCode     | untFtrAm      | untPrcSizeCd  | untOvdCd      | referenceNFor | easCd         | promoEffectiveDate | promoExpirationDate | division      | store   | itemIds           |  operatorId   | itemId           |
      | 'SPA_EPC_NETVALUE_CREATE' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '014'         | '00383' | '#notpresent'     | null          | ['0019235705707']|
      | 'DELETE_PRICE_INFO'       | '0019235705707' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '014'         | '00383' | '#notpresent'     | '#notpresent' | '#notpresent'    |
      | 'PRICING_SERVICE'         | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent' | '00383' | ['0019235705707'] | '#notpresent' | '#notpresent'    |

    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def spa_payload = payloads_array[0]
    * def upsert_price_info_payload = payloads_array[1]
    * def pricing_svc_payload = payloads_array[2]
    * set spa_payload.jsonPayload.operatorId = null
    * set pricing_svc_payload.filter.transactionDate = parser.getDate("yyyy-MM-dd", "UTC")
    * def upc = spa_payload.jsonPayload.itemId[0]
    * def division = spa_payload.jsonPayload.division
    * def store = spa_payload.jsonPayload.store

    * karate.call(test_data_generator_path, { events: [spa_payload] })

    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref',{ division: division, store: store }).facility_id

    #Validate record was successfully inserted into store_prices table
    * def effective_date_tmp = parser.parseDate(parser.getDate("yyyy-MM-dd", "UTC"), "yyyy-MM-dd", "yyyy-MM-dd'T'00:00:00'Z'")
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "SPA_EPC_NETVALUE_CREATE"}).store_prices_row
    Then match store_prices_row.item_id == upc

    #Produce pricing service call and store Pricing Service response in a variable
    When def pricingServiceCall = karate.call(pricing_feature_path + 'pricing-service-call.feature', pricing_svc_payload)
    And def pricingServiceResponse = pricingServiceCall.response[0]
    Then match pricingServiceResponse.itemId == upc
    And match pricingServiceResponse.store.location.facilityId == facility_id
    And match pricingServiceResponse.store.operatorId == '#notpresent'
    And match pricingServiceResponse.store.orderBy == ""
    And match pricingServiceResponse.store.sellBy == ""
    And match pricingServiceResponse.store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse.store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse.store.source == "ngpp-ppcrealtimeprice"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse.store.modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse.store.eventType == "SPA_EPC_NETVALUE_CREATE"
    And match pricingServiceResponse.store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse.store.regular.nFor.count == 1
    And match pricingServiceResponse.store.regular.nFor.price == 6.49

    # Cleanup
    * karate.call(test_data_generator_path, {events: [{ event: 'DELETE_PRICE_INFO', upc: upc, division: division, store: store }]})


  @smoke @regression1
  Scenario: Validate pricing via SPA flow with operator_id

    * table events
      | event                     | upc             | regularPrice  | promoPrice    | promoNFor     | maxCpnQty     | cpnNo         | referencePriceAmt | loyaltyFlag   | labelCode     | untFtrAm      | untPrcSizeCd  | untOvdCd      | referenceNFor | easCd         | promoEffectiveDate | promoExpirationDate | division      | store   | itemIds           |  operatorId   | itemId           |
      | 'SPA_EPC_NETVALUE_CREATE' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '014'         | '00383' | '#notpresent'     | 'dou1985'     | ['0019235703709']|
      | 'DELETE_PRICE_INFO'       | '0019235703709' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '014'         | '00383' | '#notpresent'     | '#notpresent' | '#notpresent'    |
      | 'PRICING_SERVICE'         | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent' | '00383' | ['0019235703709'] | '#notpresent' | '#notpresent'    |

    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def spa_payload = payloads_array[0]
    * def upsert_price_info_payload = payloads_array[1]
    * def pricing_svc_payload = payloads_array[2]
    * set pricing_svc_payload.filter.transactionDate = parser.getDate("yyyy-MM-dd", "UTC")
    * def upc = spa_payload.jsonPayload.itemId[0]
    * def division = spa_payload.jsonPayload.division
    * def store = spa_payload.jsonPayload.store

    * karate.call(test_data_generator_path, { events: [spa_payload] })

    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref',{ division: division, store: store }).facility_id

    #Validate record was successfully inserted into store_prices table
    * def effective_date_tmp = parser.parseDate(parser.getDate("yyyy-MM-dd", "UTC"), "yyyy-MM-dd", "yyyy-MM-dd'T'00:00:00'Z'")
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "SPA_EPC_NETVALUE_CREATE"}).store_prices_row
    Then match store_prices_row.item_id == upc

    #Produce pricing service call and store Pricing Service response in a variable
    When def pricingServiceCall = karate.call(pricing_feature_path + 'pricing-service-call.feature', pricing_svc_payload)
    And def pricingServiceResponse = pricingServiceCall.response[0]
    Then match pricingServiceResponse.itemId == upc
    And match pricingServiceResponse.store.location.facilityId == facility_id
    And match pricingServiceResponse.store.operatorId == 'dou1985'
    And match pricingServiceResponse.store.orderBy == "unit"
    And match pricingServiceResponse.store.sellBy == "unit"
    And match pricingServiceResponse.store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse.store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse.store.source == "ngpp-ppcrealtimeprice"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse.store.modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse.store.eventType == "SPA_EPC_NETVALUE_CREATE"
    And match pricingServiceResponse.store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse.store.regular.nFor.count == 1
    And match pricingServiceResponse.store.regular.nFor.price == 6.49

    # Cleanup
    * karate.call(test_data_generator_path, {events: [{ event: 'DELETE_PRICE_INFO', upc: upc, division: division, store: store }]})
