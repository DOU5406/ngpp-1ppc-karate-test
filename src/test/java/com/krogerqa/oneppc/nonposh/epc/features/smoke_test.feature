Feature: Positive test cases for EPC
  Background:
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def testUtility = Java.type('com.krogerqa.oneppc.utils.TestUtility')

  @smoke @regression
  Scenario: Validate epc "INSERT_REGULAR" over retail price
    * table events
      | event               | upc             | division | store   | regularPrice  | regularNFor   | itemId          | timestamp                                          |
      | 'DELETE_PRICE_INFO' | '2024103100000' | '014'    | '00406' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                                      |
      | 'UPSERT_PRICE_INFO' | '2024103100000' | '014'    | '00406' | 22.95         | 1             | '#notpresent'   | '#notpresent'                                      |
      | 'INSERT_REGULAR'    | '#notpresent'   | '014'    | '00406' | 19.50         | 2             | '2024103100000' | parser.getDate("yyy-MM-dd", -2) + "T19:51:50.311Z" |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads
    Given karate.log(payloads_array)

    * def delete_price_info = payloads_array[0]
    * def upsert_price_info = payloads_array[1]
    * def epc_insert_regular = payloads_array[2]

    * def type = epc_insert_regular.emergencyPriceChanges[0].eventType
    * def upc = upsert_price_info.upc
    * def division = upsert_price_info.division
    * def store = upsert_price_info.store
    * def effective_date = parser.parseDate(upsert_price_info.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def regular_price = epc_insert_regular.emergencyPriceChanges[0].regularPrice
    * def regular_nfor = epc_insert_regular.emergencyPriceChanges[0].regularNFor

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, upsert_price_info, epc_insert_regular] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate store_prices record in table
    * def effective_date_tmp = parser.parseDate(effective_date, "yyyy-MM-dd", "yyyy-MM-dd", "UTC") + "T00:00:00Z"
    When def store_prices_row = karate.call(cassandra_path + '@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": type}).store_prices_row

    Then match store_prices_row.item_id == upc
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_regular_unit_price_amt == "null"
    And match store_prices_row.epc_default_promo_desc == "null"
    And match store_prices_row.epc_display_template_txt == "WhiteTag"
    And match store_prices_row.epc_linked_offer_cd == "null"
    And match store_prices_row.epc_loyalty_flg == "null"
    And match store_prices_row.epc_promo_default_description == "null"
    And match store_prices_row.epc_promo_effective_ts == "null"
    And match store_prices_row.epc_promo_equalized_price_amt == "null"
    And match store_prices_row.epc_promo_equalized_price_denomination == "null"
    And match store_prices_row.epc_promo_equalized_price_unit == "null"
    And match store_prices_row.epc_promo_expiration_ts == "null"
    And match store_prices_row.epc_promo_nfor_cnt == "null"
    And match store_prices_row.epc_promo_price_amt == "null"
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    * def actual_epc_effective_date = parser.parseDate(store_prices_row.epc_regular_effective_ts, "yyyy-MM-dd")
    And match actual_epc_effective_date == effective_date
    And match store_prices_row.epc_regular_equalized_price_amt == (regular_price / regular_nfor)
    And match store_prices_row.epc_regular_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.epc_regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == regular_nfor
    And match store_prices_row.epc_regular_price_amt == regular_price
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.event_type_cd == type

    #Get Desp Kafka message
    And json message = karate.call(desp_consumer_path + '@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call(desp_consumer_path + '@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call(test_data_generator_path, { events: [delete_price_info] })

  @smoke @regression
  Scenario: Validate epc "INSERT_PROMO" over retail price
    * table events
      | event               | upc             | division      | store         | regularPrice  | regularNFor   | promoPrice    | promoNFor     | maxCpnQty     | referencePriceAmt | loyaltyFlag   | labelCode     | untFtrAm      | untPrcSizeCd  | untOvdCd      | referenceNFor | promoExpirationDate              | effDate       | itemId          | linkedOffer   | timestamp                                          |
      | 'DELETE_PRICE_INFO' | '2024103100001' | '014'         | '00406'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                    | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                      |
      | 'UPSERT_PRICE_INFO' | '2024103100001' | '014'         | '00406'       | 10.75         | 1             | '#notpresent' | '#notpresent' | null          | '0.0'             | null          | 'R014'        | 0             | null          | null          | 1             | '#notpresent'                    | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'                                      |
      | 'INSERT_PROMO'      | '#notpresent'   | '014'         | '00406'       | '#notpresent' | '#notpresent' | 7.25          | 1             | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | parser.getDate("yyyy-MM-dd", 30) | '#notpresent' | '2024103100001' | '11776'       | parser.getDate("yyy-MM-dd", -2) + "T19:51:50.311Z" |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads
    Given karate.log(payloads_array)

    * def delete_price_info = payloads_array[0]
    * def upsert_price_info = payloads_array[1]
    * def epc_insert_promo = payloads_array[2]

    * def type = epc_insert_promo.emergencyPriceChanges[0].eventType
    * def upc = upsert_price_info.upc
    * def division = upsert_price_info.division
    * def store = upsert_price_info.store
    * def effective_date = parser.parseDate(upsert_price_info.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def linked_offer_cd = epc_insert_promo.emergencyPriceChanges[0].linkedOffer
    * def linked_offer_cd_13_digits = '00100000' + linked_offer_cd
    * def epc_promo_effective = parser.parseDate(epc_insert_promo.emergencyPriceChanges[0].timestamp, "yyyy-MM-dd")
    * def epc_promo_expiration = epc_insert_promo.emergencyPriceChanges[0].promoExpirationDate
    * def regular_price = upsert_price_info.regularPrice
    * def regular_nfor = upsert_price_info.regularNFor
    * def epc_promo_price = epc_insert_promo.emergencyPriceChanges[0].promoPrice
    * def epc_promo_nfor = epc_insert_promo.emergencyPriceChanges[0].promoNFor

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, upsert_price_info, epc_insert_promo] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate store_prices record in table
    * def effective_date_tmp = parser.parseDate(effective_date, "yyyy-MM-dd", "yyyy-MM-dd", "UTC") + "T00:00:00Z"
    When def store_prices_row = karate.call(cassandra_path + '@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": type}).store_prices_row

    Then match store_prices_row.item_id == upc
    And match store_prices_row.coupon_type_cd == "N"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_regular_unit_price_amt == "null"
    And match store_prices_row.epc_default_promo_desc == "null"
    And match store_prices_row.epc_display_template_txt == "WhiteTag"
    And match store_prices_row.epc_linked_offer_cd == linked_offer_cd
    And match store_prices_row.epc_loyalty_flg == "null"
    And match store_prices_row.epc_promo_default_description == "null"
    * def promo_epc_effective_date = parser.parseDate(store_prices_row.epc_promo_effective_ts, "yyyy-MM-dd")
    And match promo_epc_effective_date == epc_promo_effective
    And match store_prices_row.epc_promo_equalized_price_amt == 0
    And match store_prices_row.epc_promo_equalized_price_denomination == "CENT"
    And match store_prices_row.epc_promo_equalized_price_unit == "PER EACH"
    * def promo_epc_expirarion_date = parser.parseDate(store_prices_row.epc_promo_expiration_ts, "yyyy-MM-dd")
    And match promo_epc_expirarion_date == epc_promo_expiration
    And match store_prices_row.epc_promo_nfor_cnt == epc_promo_nfor
    And match store_prices_row.epc_promo_price_amt == epc_promo_price
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    * def actual_epc_effective_date = parser.parseDate(store_prices_row.epc_regular_effective_ts, "yyyy-MM-dd")
    And match actual_epc_effective_date == effective_date
    And match store_prices_row.epc_regular_equalized_price_amt == 0
    And match store_prices_row.epc_regular_equalized_price_denomination == "CENT"
    And match store_prices_row.epc_regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == regular_nfor
    And match store_prices_row.epc_regular_price_amt == regular_price
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.event_type_cd == type

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call(test_data_generator_path, { events: [delete_price_info] })

  @smoke @regression
  Scenario: Validate epc "INSERT_LINKED_OFFER" over retail price
    * table events
      | event                             | upc             | division      | store         | regularPrice  | regularNFor   | referencePriceAmt | itemId          | linkedOffer   | centsOffAmount | cpurKma       | cpurDiv       | cpurCoupon      | cpurEffDate                       | cpurExpDate                      | cpurRedPrice1 | cpurRedQty    | cpurPcntItems | cpurCouponType | timestamp                                          |
      | 'DELETE_PRICE_INFO'               | '2024103100002' | 014           | '00406'       | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent'                                      |
      | 'LINKED_OFFER_DELETE_DETAILS'     | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'   | '#notpresent' | '#notpresent'  | '014'         | '014'         | '0010000028250' | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent'                                      |
      | 'LINKED_OFFER_UPSERT_DETAILS'     | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'   | '#notpresent' | '#notpresent'  | '014'         | '014'         | '0010000028250' | parser.getDate("yyyy-MM-dd", -15) | parser.getDate("yyyy-MM-dd", 30) | '2.5'         | 1             | '0'           | 'N'            | '#notpresent'                                      |
      | 'UPSERT_PRICE_INFO'               | '2024103100002' | '014'         | '00406'       | 7.99          | 1             | '0.0'             | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent'                                      |
      | 'INSERT_LINKED_OFFER'             | '#notpresent'   | '014'         | '00406'       | '#notpresent' | '#notpresent' | '#notpresent'     | '2024103100002' | '28250'       | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | parser.getDate("yyy-MM-dd", -2) + "T19:51:50.311Z" |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads
    Given karate.log(payloads_array)

    * def delete_price_info = payloads_array[0]
    * def delete_linked_offer = payloads_array[1]
    * def upsert_linked_offer = payloads_array[2]
    * def upsert_price_info = payloads_array[3]
    * def epc_insert_linked_offer = payloads_array[4]

    * def type = epc_insert_linked_offer.emergencyPriceChanges[0].eventType
    * def upc = upsert_price_info.upc
    * def division = upsert_price_info.division
    * def store = upsert_price_info.store
    * def effective_date = parser.parseDate(upsert_price_info.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def linked_offer_cd = epc_insert_linked_offer.emergencyPriceChanges[0].linkedOffer
    * def linked_offer_cd_13_digits = '00100000' + linked_offer_cd
    * def epc_promo_effective = parser.parseDate(epc_insert_linked_offer.emergencyPriceChanges[0].timestamp, "yyyy-MM-dd")
    * def promo_expiration_date = upsert_linked_offer.cpurExpDate
    * def cpurRedPrice1 = +upsert_linked_offer.cpurRedPrice1
    * def cpurRedQty = upsert_linked_offer.cpurRedQty
    * def cpurCouponType = upsert_linked_offer.cpurCouponType
    * def regular_price = upsert_price_info.regularPrice
    * def regularNFor = upsert_price_info.regularNFor

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_linked_offer, upsert_linked_offer, upsert_price_info, epc_insert_linked_offer] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate store_prices record in table
    * def effective_date_tmp = parser.parseDate(effective_date, "yyyy-MM-dd", "yyyy-MM-dd", "UTC") + "T00:00:00Z"
    When def store_prices_row = karate.call(cassandra_path + '@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": type}).store_prices_row

    Then match store_prices_row.item_id == upc
    And match store_prices_row.coupon_type_cd == cpurCouponType
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_regular_unit_price_amt == "null"
    And match store_prices_row.epc_default_promo_desc == "null"
    And match store_prices_row.epc_display_template_txt == "WhiteTag"
    And match store_prices_row.epc_linked_offer_cd == linked_offer_cd
    And match store_prices_row.epc_loyalty_flg == "null"
    And match store_prices_row.epc_promo_default_description == "null"
    * def promo_epc_effective_date = parser.parseDate(store_prices_row.epc_promo_effective_ts, "yyyy-MM-dd")
    And match promo_epc_effective_date == epc_promo_effective
    And match store_prices_row.epc_promo_equalized_price_amt == cpurRedPrice1
    And match store_prices_row.epc_promo_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.epc_promo_equalized_price_unit == "PER EACH"
    * def promo_epc_expirarion_date = parser.parseDate(store_prices_row.epc_promo_expiration_ts, "yyyy-MM-dd")
    And match promo_epc_expirarion_date == promo_expiration_date
    And match store_prices_row.epc_promo_nfor_cnt == cpurRedQty
    And match store_prices_row.epc_promo_price_amt == cpurRedPrice1
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    * def actual_epc_effective_date = parser.parseDate(store_prices_row.epc_regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_epc_effective_date == effective_date
    And match store_prices_row.epc_regular_equalized_price_amt == regular_price
    And match store_prices_row.epc_regular_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.epc_regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == regularNFor
    And match store_prices_row.epc_regular_price_amt == regular_price
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.event_type_cd == type

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_linked_offer] })


  @smoke @regression
  Scenario: Validate epc "INSERT_CENTSOFF_BY_LINKED_OFFER"
    * table events
      | event                             | upc             | division      | store         | regularPrice  | regularNFor   | referencePriceAmt | itemId          | linkedOffer   | centsOffAmount | cpurKma       | cpurDiv       | cpurCoupon      | cpurEffDate                       | cpurExpDate                      | cpurRedPrice1 | cpurRedQty    | cpurPcntItems | cpurCouponType | timestamp                                          |
      | 'DELETE_PRICE_INFO'               | '2024103100003' | 014           | '00406'       | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent'                                      |
      | 'LINKED_OFFER_DELETE_DETAILS'     | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'   | '#notpresent' | '#notpresent'  | '014'         | '014'         | '0010000011772' | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent'                                      |
      | 'LINKED_OFFER_UPSERT_DETAILS'     | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'   | '#notpresent' | '#notpresent'  | '014'         | '014'         | '0010000011772' | parser.getDate("yyyy-MM-dd", -15) | parser.getDate("yyyy-MM-dd", 30) | '14.99'       | 1             | '0'           | 'N'            | '#notpresent'                                      |
      | 'UPSERT_PRICE_INFO'               | '2024103100003' | '014'         | '00406'       | 15.70         | 1             | '0.0'             | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent'                                      |
      | 'INSERT_LINKED_OFFER'             | '#notpresent'   | '014'         | '00406'       | '#notpresent' | '#notpresent' | '#notpresent'     | '2024103100003' | '11772'       | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | parser.getDate("yyy-MM-dd", -2) + "T19:51:50.311Z" |
      | 'INSERT_CENTSOFF_BY_LINKED_OFFER' | '#notpresent'   | '014'         | '00406'       | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'   | '11772'       | 0.9            | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | parser.getDate("yyy-MM-dd") + "T19:51:50.311Z"     |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads
    Given karate.log(payloads_array)

    * def delete_price_info = payloads_array[0]
    * def delete_linked_offer = payloads_array[1]
    * def upsert_linked_offer = payloads_array[2]
    * def upsert_price_info = payloads_array[3]
    * def epc_insert_linked_offer = payloads_array[4]
    * def epc_insert_centsoff_by_linked_offer = payloads_array[5]

    * def type = epc_insert_centsoff_by_linked_offer.emergencyPriceChanges[0].eventType
    * def upc = upsert_price_info.upc
    * def division = upsert_price_info.division
    * def store = upsert_price_info.store
    * def effective_date = parser.parseDate(upsert_price_info.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def linked_offer_cd = epc_insert_centsoff_by_linked_offer.emergencyPriceChanges[0].linkedOffer
    * def epc_promo_effective = parser.parseDate(epc_insert_centsoff_by_linked_offer.emergencyPriceChanges[0].timestamp, "yyyy-MM-dd")
    * def payload_cents_off_amt = epc_insert_centsoff_by_linked_offer.emergencyPriceChanges[0].centsOffAmount
    * def linked_offer_cd_13_digits = '00100000' + epc_insert_linked_offer.emergencyPriceChanges[0].linkedOffer
    * def promo_expiration_date = upsert_linked_offer.cpurExpDate
    * def promo_reduced_qty = upsert_linked_offer.cpurRedQty

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_linked_offer, upsert_linked_offer, upsert_price_info, epc_insert_linked_offer, epc_insert_centsoff_by_linked_offer] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate store_prices record in table
    * def effective_date_tmp = parser.parseDate(effective_date, "yyyy-MM-dd", "yyyy-MM-dd", "UTC") + "T00:00:00Z"
    When def store_prices_row = karate.call(cassandra_path + '@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "INSERT_CENTSOFF_BY_LINKED_OFFER"}).store_prices_row

    Then match store_prices_row.item_id == upc
    And match store_prices_row.coupon_type_cd == 'C'
    And match store_prices_row.cents_off_amt == epc_insert_centsoff_by_linked_offer.emergencyPriceChanges[0].centsOffAmount
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_regular_unit_price_amt == "null"
    And match store_prices_row.epc_default_promo_desc == "null"
    And match store_prices_row.epc_display_template_txt == "WhiteTag"
    And match store_prices_row.epc_linked_offer_cd == linked_offer_cd
    And match store_prices_row.epc_loyalty_flg == "null"
    And match store_prices_row.epc_promo_default_description == "null"
    * def promo_epc_effective_date = parser.parseDate(store_prices_row.epc_promo_effective_ts, "yyyy-MM-dd")
    And match promo_epc_effective_date == epc_promo_effective
    And match store_prices_row.epc_promo_equalized_price_amt == 14.8
    And match store_prices_row.epc_promo_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.epc_promo_equalized_price_unit == "PER EACH"
    * def promo_epc_expirarion_date = parser.parseDate(store_prices_row.epc_promo_expiration_ts, "yyyy-MM-dd")
    And match promo_epc_expirarion_date == promo_expiration_date
    And match store_prices_row.epc_promo_nfor_cnt == promo_reduced_qty
    And match store_prices_row.epc_promo_price_amt == +(upsert_price_info.regularPrice - epc_insert_centsoff_by_linked_offer.emergencyPriceChanges[0].centsOffAmount).toFixed(1)
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    * def actual_epc_effective_date = parser.parseDate(store_prices_row.epc_regular_effective_ts, "yyyy-MM-dd")
    And match actual_epc_effective_date == effective_date
    And match store_prices_row.epc_regular_equalized_price_amt == 15.7
    And match store_prices_row.epc_regular_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.epc_regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == upsert_price_info.regularNFor
    And match store_prices_row.epc_regular_price_amt == upsert_price_info.regularPrice
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.event_type_cd == type

    #Get Desp Kafka message
    And json message = karate.call(desp_consumer_path + '@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call(desp_consumer_path + '@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_linked_offer] })

  @smoke @regression
  Scenario: Validate epc "INSERT_PERCENTOFF_BY_LINKED_OFFER"
    * table events
      | event                               | upc             | division      | store         | regularPrice  | regularNFor   | referencePriceAmt | itemId          | linkedOffer   | percentOffItems | cpurKma       | cpurDiv       | cpurCoupon      | cpurEffDate                      | cpurExpDate                     | cpurRedPrice1 | cpurRedQty    | cpurCentsOff  | cpurPcntItems | cpurBuyxGet1  | cpurCouponType | timestamp                                          |
      | 'DELETE_PRICE_INFO'                 | '2025071500004' | 014           | '00406'       | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'   | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent'                                      |
      | 'LINKED_OFFER_DELETE_DETAILS'       | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'   | '#notpresent' | '#notpresent'   | '014'         | '014'         | '0010000011773' | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent'                                      |
      | 'LINKED_OFFER_UPSERT_DETAILS'       | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'   | '#notpresent' | '#notpresent'   | '014'         | '014'         | '0010000011773' | parser.getDate("yyy-MM-dd", -15) | parser.getDate("yyy-MM-dd", 30) | '64.99'       | 1             | '#notpresent' | '0'           | '#notpresent' | 'N'            | '#notpresent'                                      |
      | 'UPSERT_PRICE_INFO'                 | '2025071500004' | '014'         | '00406'       | 15.70         | 1             | '0.0'             | '#notpresent'   | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent'                                      |
      | 'INSERT_LINKED_OFFER'               | '#notpresent'   | '014'         | '00406'       | '#notpresent' | '#notpresent' | '#notpresent'     | '2025071500004' | '11773'       | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | parser.getDate("yyy-MM-dd", -2) + "T19:51:50.311Z" |
      | 'INSERT_PERCENTOFF_BY_LINKED_OFFER' | '#notpresent'   | '014'         | '00406'       | '#notpresent' | '#notpresent' | '#notpresent'     | '2025071500004' | '11773'       | 0.3             | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  | parser.getDate("yyy-MM-dd") + "T19:51:50.311Z"     |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads
    Given karate.log(payloads_array)

    * def delete_price_info = payloads_array[0]
    * def delete_linked_offer = payloads_array[1]
    * def upsert_linked_offer = payloads_array[2]
    * def upsert_price_info = payloads_array[3]
    * def epc_insert_linked_offer = payloads_array[4]
    * def epc_insert_percentoff_by_linked_offer = payloads_array[5]

    * def type = epc_insert_percentoff_by_linked_offer.emergencyPriceChanges[0].eventType
    * def upc = upsert_price_info.upc
    * def division = upsert_price_info.division
    * def store = upsert_price_info.store
    * def effective_date = parser.parseDate(upsert_price_info.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def linked_offer_cd = epc_insert_percentoff_by_linked_offer.emergencyPriceChanges[0].linkedOffer
    * def epc_promo_effective = parser.parseDate(epc_insert_percentoff_by_linked_offer.emergencyPriceChanges[0].timestamp, "yyyy-MM-dd")
    * def payload_cents_off_amt = epc_insert_percentoff_by_linked_offer.emergencyPriceChanges[0].centsOffAmount
    * def linked_offer_cd_13_digits = '00100000' + epc_insert_linked_offer.emergencyPriceChanges[0].linkedOffer
    * def promo_expiration_date = upsert_linked_offer.cpurExpDate
    * def promo_reduced_qty = upsert_linked_offer.cpurRedQty
    * def regular_price = upsert_price_info.regularPrice
    And def expected_epc_promo_price_amt = +(regular_price - (regular_price * epc_insert_percentoff_by_linked_offer.emergencyPriceChanges[0].percentOffItems)).toFixed(2)

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_linked_offer, upsert_linked_offer, upsert_price_info, epc_insert_linked_offer, epc_insert_percentoff_by_linked_offer] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate store_prices record in table
    * def effective_date_tmp = parser.parseDate(effective_date, "yyyy-MM-dd", "yyyy-MM-dd", "UTC") + "T00:00:00Z"
    When def store_prices_row = karate.call(cassandra_path + '@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "INSERT_PERCENTOFF_BY_LINKED_OFFER"}).store_prices_row

    Then match store_prices_row.item_id == upc
    And match store_prices_row.coupon_type_cd == 'P'
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_regular_unit_price_amt == "null"
    And match store_prices_row.epc_default_promo_desc == "null"
    And match store_prices_row.epc_display_template_txt == "WhiteTag"
    And match store_prices_row.epc_linked_offer_cd == linked_offer_cd
    And match store_prices_row.epc_loyalty_flg == "null"
    And match store_prices_row.epc_promo_default_description == "null"
    * def promo_epc_effective_date = parser.parseDate(store_prices_row.epc_promo_effective_ts, "yyyy-MM-dd")
    And match promo_epc_effective_date == epc_promo_effective
    And match store_prices_row.epc_promo_equalized_price_amt == expected_epc_promo_price_amt
    And match store_prices_row.epc_promo_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.epc_promo_equalized_price_unit == "PER EACH"
    * def promo_epc_expirarion_date = parser.parseDate(store_prices_row.epc_promo_expiration_ts, "yyyy-MM-dd")
    And match promo_epc_expirarion_date == promo_expiration_date
    And match store_prices_row.epc_promo_nfor_cnt == promo_reduced_qty
    And match store_prices_row.epc_promo_price_amt == expected_epc_promo_price_amt
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    * def actual_epc_effective_date = parser.parseDate(store_prices_row.epc_regular_effective_ts, "yyyy-MM-dd")
    And match actual_epc_effective_date == effective_date
    And match store_prices_row.epc_regular_equalized_price_amt == regular_price
    And match store_prices_row.epc_regular_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.epc_regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == upsert_price_info.regularNFor
    And match store_prices_row.epc_regular_price_amt == regular_price
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.event_type_cd == type

    #Get Desp Kafka message
    And json message = karate.call(desp_consumer_path + '@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call(desp_consumer_path + '@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_linked_offer] })

  @smoke @regression
  Scenario: Validate epc "INSERT_REGULAR_BY_LINKED_OFFER"
    * table events
      | event                            | upc             | division      | store         | regularPrice  | regularNFor   | referencePriceAmt | itemId          | linkedOffer   | cpurKma       | cpurDiv       | cpurCoupon      | cpurEffDate                      | cpurExpDate                     | cpurRedPrice1 | cpurRedQty    | cpurCouponType | timestamp                                          |
      | 'DELETE_PRICE_INFO'              | '2024103100005' | 014           | '00406'       | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent'                                      |
      | 'LINKED_OFFER_DELETE_DETAILS'    | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'   | '#notpresent' | '014'         | '014'         | '0010000011774' | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent'                                      |
      | 'LINKED_OFFER_UPSERT_DETAILS'    | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'   | '#notpresent' | '014'         | '014'         | '0010000011774' | parser.getDate("yyy-MM-dd", -15) | parser.getDate("yyy-MM-dd", 30) | '14.99'       | 1             | 'N'            | '#notpresent'                                      |
      | 'UPSERT_PRICE_INFO'              | '2024103100005' | '014'         | '00406'       | 15.70         | 1             | '0.0'             | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent'                                      |
      | 'INSERT_LINKED_OFFER'            | '#notpresent'   | '014'         | '00406'       | '#notpresent' | '#notpresent' | '#notpresent'     | '2024103100005' | '11774'       | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent'  | parser.getDate("yyy-MM-dd", -2) + "T19:51:50.311Z" |
      | 'INSERT_REGULAR_BY_LINKED_OFFER' | '#notpresent'   | '014'         | '00406'       | 16.99         | 1             | '#notpresent'     | '#notpresent'   | '11774'       | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent'  | parser.getDate("yyy-MM-dd", -2) + "T19:51:50.311Z" |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads
    Given karate.log(payloads_array)

    * def delete_price_info = payloads_array[0]
    * def delete_linked_offer = payloads_array[1]
    * def upsert_linked_offer = payloads_array[2]
    * def upsert_price_info = payloads_array[3]
    * def epc_insert_linked_offer = payloads_array[4]
    * def epc_insert_regular_by_linked_offer = payloads_array[5]

    * def type = epc_insert_regular_by_linked_offer.emergencyPriceChanges[0].eventType
    * def linked_offer_cd = epc_insert_regular_by_linked_offer.emergencyPriceChanges[0].linkedOffer
    * def upc = upsert_price_info.upc
    * def division = upsert_price_info.division
    * def store = upsert_price_info.store
    * def effective_date = parser.parseDate(upsert_price_info.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def linked_offer_cd_13_digits = '00100000' + linked_offer_cd
    * def epc_promo_effective = parser.parseDate(epc_insert_percentoff_by_linked_offer.emergencyPriceChanges[0].timestamp, "yyyy-MM-dd")
    * def promo_expiration_date = upsert_linked_offer.cpurExpDate
    * def promo_reduced_qty = upsert_linked_offer.cpurRedQty
    * def cpurCouponType = upsert_linked_offer.cpurCouponType
    * def regular_price = upsert_price_info.regularPrice
    * def regularNFor = upsert_price_info.regularNFor

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_linked_offer, upsert_linked_offer, upsert_price_info, epc_insert_linked_offer, epc_insert_regular_by_linked_offer] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate store_prices record in table
    * def effective_date_tmp = parser.parseDate(effective_date, "yyyy-MM-dd", "yyyy-MM-dd", "UTC") + "T00:00:00Z"
    When def store_prices_row = karate.call(cassandra_path + '@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": type}).store_prices_row

    Then match store_prices_row.item_id == upc
    And match store_prices_row.coupon_type_cd == cpurCouponType
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_regular_unit_price_amt == "null"
    And match store_prices_row.epc_default_promo_desc == "null"
    And match store_prices_row.epc_display_template_txt == "WhiteTag"
    And match store_prices_row.epc_linked_offer_cd == linked_offer_cd
    And match store_prices_row.epc_loyalty_flg == "null"
    And match store_prices_row.epc_promo_default_description == "null"
    * def promo_epc_effective_date = parser.parseDate(store_prices_row.epc_promo_effective_ts, "yyyy-MM-dd")
    And match promo_epc_effective_date == epc_promo_effective
    And match store_prices_row.epc_promo_equalized_price_amt == expected_epc_promo_price_amt
    And match store_prices_row.epc_promo_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.epc_promo_equalized_price_unit == "PER EACH"
    * def promo_epc_expirarion_date = parser.parseDate(store_prices_row.epc_promo_expiration_ts, "yyyy-MM-dd")
    And match promo_epc_expirarion_date == promo_expiration_date
    And match store_prices_row.epc_promo_nfor_cnt == expected_epc_promo_nfor_amt
    And match store_prices_row.epc_promo_price_amt == expected_epc_promo_price_amt
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    * def actual_epc_effective_date = parser.parseDate(store_prices_row.epc_regular_effective_ts, "yyyy-MM-dd")
    And match actual_epc_effective_date == effective_date
    And match store_prices_row.epc_regular_equalized_price_amt == regular_price
    And match store_prices_row.epc_regular_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.epc_regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == regularNFor
    And match store_prices_row.epc_regular_price_amt == +regular_price.toFixed(1)
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.event_type_cd == type

    #Get Desp Kafka message
    And json message = karate.call(desp_consumer_path + '@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call(desp_consumer_path + '@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_linked_offer] })

  @smoke @regression
  Scenario: Validate epc "INSERT_REGULAR_WITH_PROMO_DELETE"
    * table events
      | event                              | upc             | division      | store         | regularPrice  | regularNFor   | referencePriceAmt | itemId          | linkedOffer   | cpurKma       | cpurDiv       | cpurCoupon      | cpurEffDate                      | cpurExpDate                     | cpurRedPrice1 | cpurRedQty    | cpurCouponType | timestamp                                          |
      | 'DELETE_PRICE_INFO'                | '2024103100006' | 014           | '00406'       | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent'                                      |
      | 'LINKED_OFFER_DELETE_DETAILS'      | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'   | '#notpresent' | '014'         | '014'         | '0010000011775' | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent'                                      |
      | 'LINKED_OFFER_UPSERT_DETAILS'      | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'   | '#notpresent' | '014'         | '014'         | '0010000011775' | parser.getDate("yyy-MM-dd", -15) | parser.getDate("yyy-MM-dd", 30) | '10.99'       | 1             | 'N'            | '#notpresent'                                      |
      | 'UPSERT_PRICE_INFO'                | '2024103100006' | '014'         | '00406'       | 12.00         | 1             | '0.0'             | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent'                                      |
      | 'INSERT_LINKED_OFFER'              | '#notpresent'   | '014'         | '00406'       | '#notpresent' | '#notpresent' | '#notpresent'     | '2024103100006' | '11775'       | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent'  | parser.getDate("yyy-MM-dd", -2) + "T19:51:50.311Z" |
      | 'INSERT_REGULAR_WITH_PROMO_DELETE' | '#notpresent'   | '014'         | '00406'       | 10.99         | 1             | '#notpresent'     | '2024103100006' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent'  | parser.getDate("yyy-MM-dd", -2) + "T19:51:50.311Z" |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads
    Given karate.log(payloads_array)

    * def delete_price_info = payloads_array[0]
    * def delete_linked_offer = payloads_array[1]
    * def upsert_linked_offer = payloads_array[2]
    * def upsert_price_info = payloads_array[3]
    * def epc_insert_linked_offer = payloads_array[4]
    * def epc_insert_regular_with_delete_promo = payloads_array[5]

    * def type = epc_insert_regular_with_delete_promo.emergencyPriceChanges[0].eventType
    * def upc = upsert_price_info.upc
    * def division = upsert_price_info.division
    * def store = upsert_price_info.store
    * def effective_date = parser.parseDate(upsert_price_info.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def regular_price = epc_insert_regular_with_delete_promo.emergencyPriceChanges[0].regularPrice
    * def regularNFor = epc_insert_regular_with_delete_promo.emergencyPriceChanges[0].regularNFor

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_linked_offer, upsert_linked_offer, upsert_price_info, epc_insert_linked_offer, epc_insert_regular_with_delete_promo] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate store_prices record in table
    * def effective_date_tmp = parser.parseDate(effective_date, "yyyy-MM-dd", "yyyy-MM-dd", "UTC") + "T00:00:00Z"
    When def store_prices_row = karate.call(cassandra_path + '@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": type}).store_prices_row

    Then match store_prices_row.item_id == upc
    And match store_prices_row.coupon_type_cd == "null"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_regular_unit_price_amt == "null"
    And match store_prices_row.epc_default_promo_desc == "null"
    And match store_prices_row.epc_display_template_txt == "WhiteTag"
    And match store_prices_row.epc_linked_offer_cd == "null"
    And match store_prices_row.epc_loyalty_flg == "null"
    And match store_prices_row.epc_promo_default_description == "null"
    And match store_prices_row.epc_promo_effective_ts == "null"
    And match store_prices_row.epc_promo_equalized_price_amt == "null"
    And match store_prices_row.epc_promo_equalized_price_denomination == "null"
    And match store_prices_row.epc_promo_equalized_price_unit == "null"
    And match store_prices_row.epc_promo_expiration_ts == "null"
    And match store_prices_row.epc_promo_nfor_cnt == "null"
    And match store_prices_row.epc_promo_price_amt == "null"
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    * def actual_epc_effective_date = parser.parseDate(store_prices_row.epc_regular_effective_ts, "yyyy-MM-dd")
    And match actual_epc_effective_date == effective_date
    And match store_prices_row.epc_regular_equalized_price_amt == regular_price
    And match store_prices_row.epc_regular_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.epc_regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == regularNFor
    And match store_prices_row.epc_regular_price_amt == regular_price
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.epc_type_txt == "null"
    And match store_prices_row.event_type_cd == type

    #Get Desp Kafka message
    And json message = karate.call(desp_consumer_path + '@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call(desp_consumer_path + '@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_linked_offer] })

  @smoke @regression
  Scenario: Validate epc "DELETE_PROMO"
    * table events
      | event                         | upc             | division      | store         | regularPrice  | regularNFor   | referencePriceAmt | itemId          | linkedOffer   | cpurKma       | cpurDiv       | cpurCoupon      | cpurEffDate                      | cpurExpDate                     | cpurRedPrice1 | cpurRedQty    | cpurCouponType | timestamp                                          |
      | 'DELETE_PRICE_INFO'           | '2024103100007' | 014           | '00406'       | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent'                                      |
      | 'LINKED_OFFER_DELETE_DETAILS' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'   | '#notpresent' | '014'         | '014'         | '0010000011776' | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent'                                      |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'   | '#notpresent' | '014'         | '014'         | '0010000011776' | parser.getDate("yyy-MM-dd", -15) | parser.getDate("yyy-MM-dd", 30) | '10.99'       | 1             | 'N'            | '#notpresent'                                      |
      | 'UPSERT_PRICE_INFO'           | '2024103100007' | '014'         | '00406'       | 12.00         | 1             | '0.0'             | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent'                                      |
      | 'INSERT_LINKED_OFFER'         | '#notpresent'   | '014'         | '00406'       | '#notpresent' | '#notpresent' | '#notpresent'     | '2024103100007' | '11776'       | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent'  | parser.getDate("yyy-MM-dd", -2) + "T19:51:50.311Z" |
      | 'DELETE_PROMO'                | '#notpresent'   | '014'         | '00406'       | '#notpresent' | '#notpresent' | '#notpresent'     | '2024103100007' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent'  | parser.getDate("yyy-MM-dd", -2) + "T19:51:50.311Z" |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads
    Given karate.log(payloads_array)

    * def delete_price_info = payloads_array[0]
    * def delete_linked_offer = payloads_array[1]
    * def upsert_linked_offer = payloads_array[2]
    * def upsert_price_info = payloads_array[3]
    * def epc_insert_linked_offer = payloads_array[4]
    * def epc_delete_promo = payloads_array[5]

    * def type = epc_delete_promo.emergencyPriceChanges[0].eventType
    * def upc = upsert_price_info.upc
    * def division = upsert_price_info.division
    * def store = upsert_price_info.store
    * def effective_date = parser.parseDate(upsert_price_info.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def regular_price = upsert_price_info.regularPrice
    * def regular_nfor = upsert_price_info.regularNFor

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_linked_offer, upsert_linked_offer, upsert_price_info, epc_insert_linked_offer, epc_delete_promo] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate store_prices record in table
    * def effective_date_tmp = parser.parseDate(effective_date, "yyyy-MM-dd", "yyyy-MM-dd", "UTC") + "T00:00:00Z"
    When def store_prices_row = karate.call(cassandra_path + '@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": type}).store_prices_row

    Then match store_prices_row.item_id == upc
    And match store_prices_row.coupon_type_cd == "null"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_regular_unit_price_amt == "null"
    And match store_prices_row.epc_default_promo_desc == "null"
    And match store_prices_row.epc_display_template_txt == "WhiteTag"
    And match store_prices_row.epc_linked_offer_cd == "null"
    And match store_prices_row.epc_loyalty_flg == "null"
    And match store_prices_row.epc_promo_default_description == "null"
    And match store_prices_row.epc_promo_effective_ts == "null"
    And match store_prices_row.epc_promo_equalized_price_amt == "null"
    And match store_prices_row.epc_promo_equalized_price_denomination == "null"
    And match store_prices_row.epc_promo_equalized_price_unit == "null"
    And match store_prices_row.epc_promo_expiration_ts == "null"
    And match store_prices_row.epc_promo_nfor_cnt == "null"
    And match store_prices_row.epc_promo_price_amt == "null"
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    * def actual_epc_effective_date = parser.parseDate(store_prices_row.epc_regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_epc_effective_date == effective_date
    And match store_prices_row.epc_regular_equalized_price_amt == regular_price
    And match store_prices_row.epc_regular_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.epc_regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == regular_nfor
    And match store_prices_row.epc_regular_price_amt == regular_price
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.epc_type_txt == "null"
    And match store_prices_row.event_type_cd == type

    #Get Desp Kafka message
    And json message = karate.call(desp_consumer_path + '@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call(desp_consumer_path + '@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_linked_offer] })