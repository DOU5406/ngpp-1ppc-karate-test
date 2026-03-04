Feature: Positive test cases for EPC
  Background:
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def testUtility = Java.type('com.krogerqa.oneppc.utils.TestUtility')

    * table events
      | event                               | upc             | division      | store         | regularPrice  | regularNFor   | promoPrice    | promoNFor     | maxCpnQty     | cpnNo         | referencePriceAmt | twoTierEligibleFlag | loyaltyFlag   | labelCode     | untFtrAm      | untPrcSizeCd  | untOvdCd      | referenceNFor | easCd         | promoEffectiveDate | promoExpirationDate | effDate       | itemId          | linkedOffer   | percentOffItems | centsOffAmount | timestamp                  |
      | 'UPSERT_PRICE_INFO'                 | '2025041500003' | '014'         | '00383'       | 2.95          | 1             | '#notpresent' | '#notpresent' | null          | '#notpresent' | '4.51'            | 'Y'                 | null          | 'TWTR'        | 0             | null          | null          | 1             | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_LINKED_OFFER'               | '#notpresent'   | '014'         | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent' | '2025041500003' | '28250'       | '#notpresent'   | '#notpresent'  | '#notpresent'              |

    * def payloads_array = karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature@test_data_generator', { data: { events: events } }).final_payloads

    #Read and mock the test payload
    * table events
      | event                         | cpurKma | cpurDiv | cpurCoupon      | cpurEffDate                      | cpurExpDate                     | cpurRedPrice1 | cpurRedQty    | cpurCentsOff  | cpurPcntItems | cpurBuyxGet1  | cpurCouponType |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '014'   | '014'   | '0010000028250' | parser.getDate("yyy-MM-dd", -15) | parser.getDate("yyy-MM-dd", 30) | '2.5'         | 1             | '#notpresent' | '0'           | '#notpresent' | 'N'            |

    * def loud_payloads_array = karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature@test_data_generator', { data: { events: events } }).final_payloads

  @regression
  Scenario: Validate epc "INSERT_REGULAR" disables 2T fields
    * table events
      | event               | upc             | division | store   | regularPrice  | regularNFor   | referencePriceAmt | itemId          | label         | twoTierEligibleFlag | timestamp                                          |
      | 'DELETE_PRICE_INFO' | '2024103100008' | '014'    | '00406' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'   | 'TWTR'        | '#notpresent'       | '#notpresent'                                      |
      | 'UPSERT_PRICE_INFO' | '2024103100008' | '014'    | '00406' | 2.95          | 1             | '4.51'            | '#notpresent'   | '#notpresent' | 'Y'                 | '#notpresent'                                      |
      | 'INSERT_REGULAR'    | '#notpresent'   | '014'    | '00406' | 3.99          | 1             | '#notpresent'     | '2024103100008' | '#notpresent' | '#notpresent'       | parser.getDate("yyy-MM-dd", -2) + "T19:51:50.311Z" |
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
    And match store_prices_row.epc_regular_equalized_price_amt == regular_price
    And match store_prices_row.epc_regular_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.epc_regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == regular_nfor
    And match store_prices_row.epc_regular_price_amt == regular_price
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.event_type_cd == type
    And match store_prices_row.two_tier_eligible_flag == "null"
    And match store_prices_row.display_template_txt == "WhiteTag"
    And match store_prices_row.reference_nfor_cnt == "null"
    And match store_prices_row.reference_price_amt == "null"
    And match store_prices_row.label_cd == "null"

    #Get Desp Kafka message
    And json message = karate.call(desp_consumer_path + '@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call(desp_consumer_path + '@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call(test_data_generator_path, { events: [delete_price_info] })

  @regression1
  Scenario: Validate epc "INSERT_REGULAR_WITH_PROMO_DELETE" disables 2T fields
    * table events
      | event                              | upc             | division | store   | regularPrice  | regularNFor   | maxCpnQty     | referencePriceAmt | loyaltyFlag   | labelCode     | twoTierEligibleFlag | untFtrAm      | untPrcSizeCd  | untOvdCd      | referenceNFor | itemId          |
      | 'DELETE_PRICE_INFO'                | '2024103100009' | '014'    | '00383' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   |
      | 'UPSERT_PRICE_INFO'                | '2024103100009' | '014'    | '00383' | 2.95          | 1             | null          | '4.51'            | null          | 'TWTR'        | 'Y'                 | 0             | null          | null          | 1             | '#notpresent'   |
      | 'INSERT_REGULAR_WITH_PROMO_DELETE' | '#notpresent'   | '014'    | '00383' | 1.99          | 1             | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '2024103100009' |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads
    Given karate.log(payloads_array)

    * def delete_price_info = payloads_array[0]
    * def upsert_price_info = payloads_array[1]
    * def epc_insert_regular_with_promo_delete = payloads_array[2]

    * def type = epc_insert_regular_with_promo_delete.emergencyPriceChanges[0].eventType
    * def upc = upsert_price_info.upc
    * def division = upsert_price_info.division
    * def store = upsert_price_info.store
    * def effective_date = parser.parseDate(upsert_price_info.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def regular_price = epc_insert_regular_with_promo_delete.emergencyPriceChanges[0].regularPrice
    * def regular_nfor = epc_insert_regular_with_promo_delete.emergencyPriceChanges[0].regularNFor

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, upsert_price_info, epc_insert_regular_with_promo_delete] })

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
    And match store_prices_row.epc_regular_equalized_price_amt == 0
    And match store_prices_row.epc_regular_equalized_price_denomination == "CENT"
    And match store_prices_row.epc_regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == regular_nfor
    And match store_prices_row.epc_regular_price_amt == regular_price
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.event_type_cd == type
    And match store_prices_row.two_tier_eligible_flag == "null"
    And match store_prices_row.display_template_txt == "PriceDrop"
    And match store_prices_row.reference_nfor_cnt == "null"
    And match store_prices_row.reference_price_amt == "null"
    And match store_prices_row.label_cd == "null"

    #Get Desp Kafka message
    And json message = karate.call(desp_consumer_path + '@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call(desp_consumer_path + '@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call(test_data_generator_path, { events: [delete_price_info] })

  @regression
  Scenario: Validate epc "INSERT_PROMO" is not applied over TwoTier price
    * table events
      | event               | upc             | division | store   | regularPrice  | regularNFor   | promoPrice    | promoNFor     | maxCpnQty     | cpnNo         | referencePriceAmt | twoTierEligibleFlag | loyaltyFlag   | labelCode     | untFtrAm      | untPrcSizeCd  | untOvdCd      | referenceNFor | easCd         | promoEffectiveDate | promoExpirationDate              | effDate       | itemId          | linkedOffer   | percentOffItems | centsOffAmount | timestamp                                          |
      | 'DELETE_PRICE_INFO' | '2024103100010' | '014'    | '00383' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'                    | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'   | '#notpresent'  | '#notpresent'                                      |
      | 'UPSERT_PRICE_INFO' | '2024103100010' | '014'    | '00383' | 2.95          | 1             | '#notpresent' | '#notpresent' | null          | '#notpresent' | '4.51'            | 'Y'                 | null          | 'TWTR'        | 0             | null          | null          | 1             | '#notpresent' | '#notpresent'      | '#notpresent'                    | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'   | '#notpresent'  | '#notpresent'                                      |
      | 'INSERT_PROMO'      | '#notpresent'   | '014'    | '00383' | '#notpresent' | '#notpresent' | 1.25          | 1             | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | parser.getDate("yyyy-MM-dd", 30) | '#notpresent' | '2024103100010' | '17208'       | '#notpresent'   | '#notpresent'  | parser.getDate("yyy-MM-dd", -2) + "T19:51:50.311Z" |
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
    * def reference_price = upsert_price_info.referencePriceAmt
    * def reference_nfor = upsert_price_info.referenceNFor

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, upsert_price_info, epc_insert_promo] })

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
    And match store_prices_row.epc_display_template_txt == "null"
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
    And match store_prices_row.epc_regular_equalized_price_amt == "null"
    And match store_prices_row.epc_regular_equalized_price_denomination == "null"
    And match store_prices_row.epc_regular_equalized_price_unit == "null"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == "null"
    And match store_prices_row.epc_regular_price_amt == "null"
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.event_type_cd == "STORE_PRICE_UPDATE_EVENT"
    And match store_prices_row.reference_nfor_cnt == reference_nfor
    And match store_prices_row.reference_price_amt == reference_price
    And match store_prices_row.label_cd == "TWTR"
    And match store_prices_row.two_tier_eligible_flag == "Y"
    And match store_prices_row.event_type_cd == "STORE_PRICE_UPDATE_EVENT"

    #Get Desp Kafka message
    And json message = karate.call(desp_consumer_path + '@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call(desp_consumer_path + '@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call(test_data_generator_path, { events: [delete_price_info] })

  @regression
  Scenario: Validate epc "INSERT_LINKED_OFFER" not applied over TwoTier price
    * table events
      | event                         | upc             | division      | store         | regularPrice  | regularNFor   | maxCpnQty     | referencePriceAmt | twoTierEligibleFlag | loyaltyFlag   | labelCode     | untFtrAm      | untPrcSizeCd  | untOvdCd      | referenceNFor | effDate         | itemId        | timestamp     | cpurKma       | cpurDiv       | cpurCoupon      | cpurEffDate                       | cpurExpDate                      | cpurRedPrice1 | cpurRedQty    | cpurPcntItems | cpurCouponType |
      | 'DELETE_PRICE_INFO'           | '2024103100011' | '014'         | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  |
      | 'LINKED_OFFER_DELETE_DETAILS' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '014'         | '014'         | '0010000028250' | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '014'         | '014'         | '0010000028250' | parser.getDate("yyyy-MM-dd", -15) | parser.getDate("yyyy-MM-dd", 30) | '2.5'         | 1             | '0'           | 'N'            |
      | 'UPSERT_PRICE_INFO'           | '2024103100011' | '014'         | '00383'       | 2.95          | 1             | None          | '4.51'            | 'Y'                 | None          | 'TWTR'        | 0             | None          | None          | 1             | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  |
      | 'INSERT_LINKED_OFFER'         | '#notpresent'   | '014'         | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '2024103100011' | '28250'       | None          | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'  |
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
    * def reference_price = upsert_price_info.referencePriceAmt
    * def reference_nfor = upsert_price_info.referenceNFor

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_linked_offer, upsert_linked_offer, upsert_price_info, epc_insert_linked_offer] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate store_prices record in table
    * def effective_date_tmp = parser.parseDate(effective_date, "yyyy-MM-dd", "yyyy-MM-dd", "UTC") + "T00:00:00Z"
    When def store_prices_row = karate.call(cassandra_path + '@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": type}).store_prices_row

    Then match store_prices_row.item_id == upc
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_regular_unit_price_amt == "null"
    And match store_prices_row.epc_default_promo_desc == "null"
    And match store_prices_row.epc_display_template_txt == "null"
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
    And match store_prices_row.epc_regular_equalized_price_amt == "null"
    And match store_prices_row.epc_regular_equalized_price_denomination == "null"
    And match store_prices_row.epc_regular_equalized_price_unit == "null"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == "null"
    And match store_prices_row.epc_regular_price_amt == "null"
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.event_type_cd == "STORE_PRICE_UPDATE_EVENT"
    And match store_prices_row.reference_nfor_cnt == reference_nfor
    And match store_prices_row.reference_price_amt == reference_price
    And match store_prices_row.label_cd == "TWTR"
    And match store_prices_row.two_tier_eligible_flag == "Y"
    And match store_prices_row.event_type_cd == "STORE_PRICE_UPDATE_EVENT"

    #Get Desp Kafka message
    And json message = karate.call(desp_consumer_path + '@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call(desp_consumer_path + '@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call(test_data_generator_path, { events: [delete_price_info] })