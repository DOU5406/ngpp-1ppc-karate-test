Feature: epc non posh consumer
  Background:
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def testUtility = Java.type('com.krogerqa.oneppc.utils.TestUtility')

  @regression
  Scenario: Validate streaming for "INSERT_REGULAR" after a Regular Retail Upsert
    * table events
      | event               | upc             | division | store   | regularPrice  | regularNFor   | maxCpnQty     | referencePriceAmt | loyaltyFlag   | labelCode     | untFtrAm      | untPrcSizeCd  | untOvdCd      | referenceNFor | itemId          | timestamp                                          |
      | 'DELETE_PRICE_INFO' | '1702202400000' | '014'    | '00383' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                                      |
      | 'UPSERT_PRICE_INFO' | '1702202400000' | '014'    | '00383' | 9.95          | 1             | null          | 10.0              | 'L'           | 'R014'        | 0             | null          | null          | 1             | '#notpresent'   | '#notpresent'                                      |
      | 'INSERT_REGULAR'    | '#notpresent'   | '014'    | '00383' | 9.80          | 1             | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '1702202400000' | parser.getDate("yyy-MM-dd", -2) + "T19:51:50.311Z" |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads
    Given karate.log(payloads_array)

    * def delete_price_info = payloads_array[0]
    * def upsert_price_info = payloads_array[1]
    * def epc_insert_regular = payloads_array[2]

    * def division = upsert_price_info.division
    * def store = upsert_price_info.store
    * def upc = upsert_price_info.upc
    * def effective_date = parser.parseDate(upsert_price_info.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_tmp = effective_date + "T00:00:00Z"
    * def type = epc_insert_regular.emergencyPriceChanges[0].eventType

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, upsert_price_info, epc_insert_regular] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate store_prices record in table
    When def store_prices_row = karate.call(cassandra_path + '@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": type}).store_prices_row

    #Get Desp Kafka message
    And json message = karate.call(desp_consumer_path + '@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call(desp_consumer_path + '@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call(test_data_generator_path, { events: [delete_price_info] })

  @regression
  Scenario: Validate streaming for "INSERT_REGULAR" after a Promo Upsert
    * table events
      | event               | upc             | division | store   | regularPrice  | regularNFor   | promoPrice    | promoNFor     | maxCpnQty     | cpnNo           | referencePriceAmt | loyaltyFlag   | labelCode     | untFtrAm      | untPrcSizeCd  | untOvdCd      | referenceNFor | promoEffectiveDate                | promoExpirationDate              | effDate                           | itemId          | timestamp                                          |
      | 'DELETE_PRICE_INFO' | '1702202400001' | '014'    | '00383' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                     | '#notpresent'                    | '#notpresent'                     | '#notpresent'   | '#notpresent'                                      |
      | 'UPSERT_PRICE_INFO' | '1702202400001' | '014'    | '00383' | 12            | 2             | 10.50         | 2             | 99            | '0010000024197' | 11.50             | null          | 'PSF1'        | 0             | null          | null          | 1             | parser.getDate("MM/dd/yyyy", -15) | parser.getDate("MM/dd/yyyy", 30) | parser.getDate("MM/dd/yyyy", -16) | '#notpresent'   | '#notpresent'                                      |
      | 'INSERT_REGULAR'    | '#notpresent'   | '014'    | '00383' | 11.80         | 1             | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                     | '#notpresent'                    | '#notpresent'                     | '1702202400001' | parser.getDate("yyy-MM-dd", -2) + "T19:51:50.311Z" |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads
    Given karate.log(payloads_array)

    * def delete_price_info = payloads_array[0]
    * def upsert_price_info = payloads_array[1]
    * def epc_insert_regular = payloads_array[2]

    * def division = upsert_price_info.division
    * def store = upsert_price_info.store
    * def upc = upsert_price_info.upc
    * def effective_date = parser.parseDate(upsert_price_info.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_tmp = effective_date + "T00:00:00Z"
    * def type = epc_insert_regular.emergencyPriceChanges[0].eventType

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, upsert_price_info, epc_insert_regular] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate store_prices record in table
    When def store_prices_row = karate.call(cassandra_path + '@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": type}).store_prices_row

    #Get Desp Kafka message
    And json message = karate.call(desp_consumer_path + '@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call(desp_consumer_path + '@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call(test_data_generator_path, { events: [delete_price_info] })

  @regression
  Scenario: Validate streaming for "INSERT_PROMO" after a Promo Upsert
    * table events
      | event               | upc             | division | store   | regularPrice  | regularNFor   | promoPrice    | promoNFor     | maxCpnQty     | cpnNo           | referencePriceAmt | loyaltyFlag   | labelCode     | untFtrAm      | untPrcSizeCd  | untOvdCd      | referenceNFor | easCd         | promoEffectiveDate                | promoExpirationDate              | effDate                           | itemId          | linkedOffer   | percentOffItems | centsOffAmount | timestamp                                          |
      | 'DELETE_PRICE_INFO' | '1702202400002' | '014'    | '00383' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                     | '#notpresent'                    | '#notpresent'                     | '#notpresent'   | '#notpresent' | '#notpresent'   | '#notpresent'  | '#notpresent'                                      |
      | 'UPSERT_PRICE_INFO' | '1702202400002' | '014'    | '00383' | 10.99         | 1             | 9.50          | 1             | 99            | '0010000024199' | 10.50             | null          | 'PSF1'        | 0             | null          | null          | 1             | '#notpresent' | parser.getDate("MM/dd/yyyy", -15) | parser.getDate("MM/dd/yyyy", 30) | parser.getDate("MM/dd/yyyy", -16) | '#notpresent'   | '#notpresent' | '#notpresent'   | '#notpresent'  | '#notpresent'                                      |
      | 'INSERT_PROMO'      | '#notpresent'   | '014'    | '00383' | '#notpresent' | '#notpresent' | 9.10          | 1             | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                     | parser.getDate("yyyy-MM-dd", 30) | '#notpresent'                     | '1702202400002' | '24199'       | '#notpresent'   | '#notpresent'  | parser.getDate("yyy-MM-dd", -2) + "T19:51:50.311Z" |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads
    Given karate.log(payloads_array)

    * def delete_price_info = payloads_array[0]
    * def upsert_price_info = payloads_array[1]
    * def epc_insert_promo = payloads_array[2]

    * def division = upsert_price_info.division
    * def store = upsert_price_info.store
    * def upc = upsert_price_info.upc
    * def effective_date = parser.parseDate(upsert_price_info.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_tmp = effective_date + "T00:00:00Z"
    * def type = epc_insert_promo.emergencyPriceChanges[0].eventType

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, upsert_price_info, epc_insert_promo] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate store_prices record in table
    When def store_prices_row = karate.call(cassandra_path + '@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": type}).store_prices_row

    #Get Desp Kafka message
    And json message = karate.call(desp_consumer_path + '@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call(desp_consumer_path + '@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call(test_data_generator_path, { events: [delete_price_info] })

  @regression
  Scenario: Validate streaming for "DELETE_PROMO" after another INSERT_PROMO
    * table events
      | event                         | upc             | division      | store         | regularPrice  | regularNFor   | promoPrice    | promoNFor     | referencePriceAmt | loyaltyFlag   | labelCode     | untFtrAm      | untPrcSizeCd  | untOvdCd      | referenceNFor | promoEffectiveDate                | promoExpirationDate              | effDate                           | itemId          | linkedOffer   | timestamp                                          | cpurKma       | cpurDiv       | cpurCoupon      | cpurEffDate                      | cpurExpDate                     | cpurRedPrice1 | cpurRedQty    | cpurCouponType |
      | 'DELETE_PRICE_INFO'           | '1702202400009' | '014'         | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                     | '#notpresent'                    | '#notpresent'                     | '#notpresent'   | '#notpresent' | '#notpresent'                                      | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent'  |
      | 'LINKED_OFFER_DELETE_DETAILS' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                     | '#notpresent'                    | '#notpresent'                     | '#notpresent'   | '#notpresent' | '#notpresent'                                      | '014'         | '014'         | '0010000024200' | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent'  |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                     | '#notpresent'                    | '#notpresent'                     | '#notpresent'   | '#notpresent' | '#notpresent'                                      | '014'         | '014'         | '0010000024200' | parser.getDate("yyy-MM-dd", -15) | parser.getDate("yyy-MM-dd", 30) | '9.99'        | 1             | 'N'            |
      | 'UPSERT_PRICE_INFO'           | '1702202400009' | '014'         | '00383'       | 10.99         | 1             | '#notpresent' | '#notpresent' | 10.50             | null          | 'R014'        | 0             | null          | null          | 1             | parser.getDate("MM/dd/yyyy", -15) | parser.getDate("MM/dd/yyyy", 30) | parser.getDate("MM/dd/yyyy", -16) | '#notpresent'   | '#notpresent' | '#notpresent'                                      | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent'  |
      | 'INSERT_LINKED_OFFER'         | '#notpresent'   | '014'         | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                     | '#notpresent'                    | '#notpresent'                     | '1702202400009' | '24200'       | parser.getDate("yyy-MM-dd", -2) + "T19:51:50.311Z" | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent'  |
      | 'INSERT_PROMO'                | '#notpresent'   | '014'         | '00383'       | '#notpresent' | '#notpresent' | 9.10          | 1             | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                     | parser.getDate("yyy-MM-dd", 29)  | '#notpresent'                     | '1702202400009' | '24200'       | parser.getDate("yyy-MM-dd", -2) + "T19:51:50.311Z" | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent'  |
      | 'DELETE_PROMO'                | '#notpresent'   | '014'         | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                     | '#notpresent'                    | '#notpresent'                     | '1702202400009' | '#notpresent' | parser.getDate("yyy-MM-dd", -2) + "T19:51:50.311Z" | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent'  |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads
    Given karate.log(payloads_array)

    * def delete_price_info = payloads_array[0]
    * def delete_linked_offer = payloads_array[1]
    * def upsert_linked_offer = payloads_array[2]
    * def upsert_price_info = payloads_array[3]
    * def epc_insert_linked_offer = payloads_array[4]
    * def epc_insert_promo = payloads_array[5]
    * def epc_delete_promo = payloads_array[6]

    * def division = upsert_price_info.division
    * def store = upsert_price_info.store
    * def upc = upsert_price_info.upc
    * def effective_date = parser.parseDate(upsert_price_info.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_tmp = effective_date + "T00:00:00Z"
    * def type = epc_delete_promo.emergencyPriceChanges[0].eventType

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_linked_offer, upsert_linked_offer, upsert_price_info, epc_insert_linked_offer, epc_insert_promo, epc_delete_promo] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate store_prices record in table
    When def store_prices_row = karate.call(cassandra_path + '@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": type}).store_prices_row

    #Get Desp Kafka message
    And json message = karate.call(desp_consumer_path + '@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call(desp_consumer_path + '@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call(test_data_generator_path, { events: [delete_price_info] })

  @regression
  Scenario: Validate streaming for "INSERT_PROMO" just for the current price
    * table events
      | event                         | upc             | division      | store         | regularPrice  | regularNFor   | promoPrice    | promoNFor     | maxCpnQty     | cpnNo           | referencePriceAmt | loyaltyFlag   | labelCode     | untFtrAm      | untPrcSizeCd  | untOvdCd      | referenceNFor | promoEffectiveDate                | promoExpirationDate              | effDate                           | itemId          | linkedOffer   | timestamp                                           | cpurKma       | cpurDiv       | cpurCoupon      | cpurEffDate                      | cpurExpDate                     | cpurRedPrice1 | cpurRedQty    | cpurCouponType |
      | 'DELETE_PRICE_INFO'           | '1702202400010' | '014'         | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                     | '#notpresent'                    | '#notpresent'                     | '#notpresent'   | '#notpresent' | '#notpresent'                                       | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent'  |
      | 'LINKED_OFFER_DELETE_DETAILS' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                     | '#notpresent'                    | '#notpresent'                     | '#notpresent'   | '#notpresent' | '#notpresent'                                       | '014'         | '014'         | '0010000024201' | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent'  |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                     | '#notpresent'                    | '#notpresent'                     | '#notpresent'   | '#notpresent' | '#notpresent'                                       | '014'         | '014'         | '0010000024201' | parser.getDate("yyy-MM-dd", -15) | parser.getDate("yyy-MM-dd", 30) | '9.99'        | 1             | 'N'            |
      | 'UPSERT_PRICE_INFO'           | '1702202400010' | '014'         | '00383'       | 22.50         | 1             | 18.10         | 1             | 99            | '0010000024201' | 10.50             | null          | 'NEWI'        | 0             | null          | null          | 1             | parser.getDate("MM/dd/yyyy", -30) | parser.getDate("MM/dd/yyyy", 30) | parser.getDate("MM/dd/yyyy", -30) | '#notpresent'   | '#notpresent' | '#notpresent'                                       | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent'  |
      | 'UPSERT_PRICE_INFO'           | '1702202400010' | '014'         | '00383'       | 24.19         | 1             | 19.50         | 1             | 99            | '0010000024201' | 12.99             | null          | 'NEWI'        | 0             | null          | null          | 1             | parser.getDate("MM/dd/yyyy", -15) | parser.getDate("MM/dd/yyyy", 60) | parser.getDate("MM/dd/yyyy", -15) | '#notpresent'   | '#notpresent' | '#notpresent'                                       | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent'  |
      | 'INSERT_PROMO'                | '#notpresent'   | '014'         | '00383'       | '#notpresent' | '#notpresent' | 17.15         | 1             | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                     | parser.getDate("yyy-MM-dd", 29)  | '#notpresent'                     | '1702202400010' | '24201'       | parser.getDate("yyy-MM-dd", -16) + "T19:51:50.311Z" | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent'  |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads
    Given karate.log(payloads_array)

    * def delete_price_info = payloads_array[0]
    * def delete_linked_offer = payloads_array[1]
    * def upsert_linked_offer = payloads_array[2]
    * def upsert_price_info = payloads_array[3]
    * def upsert_price_info_2 = payloads_array[4]
    * def epc_insert_promo = payloads_array[5]

    * def division = upsert_price_info.division
    * def store = upsert_price_info.store
    * def upc = upsert_price_info.upc
    * def effective_date = parser.parseDate(upsert_price_info_2.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_tmp = effective_date + "T00:00:00Z"
    * def type = epc_insert_promo.emergencyPriceChanges[0].eventType

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_linked_offer, upsert_linked_offer, upsert_price_info, upsert_price_info_2, epc_insert_promo] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate store_prices record in table
    And karate.log(effective_date_tmp)
    When def store_prices_row = karate.call(cassandra_path + '@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": type}).store_prices_row

    #Get Desp Kafka message
    And json message = karate.call(desp_consumer_path + '@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call(desp_consumer_path + '@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call(test_data_generator_path, { events: [delete_price_info] })