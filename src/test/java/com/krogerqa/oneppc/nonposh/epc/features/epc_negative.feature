Feature: Negative test cases for EPC
  Background:
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def testUtility = Java.type('com.krogerqa.oneppc.utils.TestUtility')

  @regression
  Scenario: Validate 'INSERT_PERCENTOFF_BY_LINKED_OFFER' not applied if 'INSERT_LINKED_OFFER' event missing
    * table events
      | event                               | upc             | division      | store         | regularPrice  | regularNFor   | maxCpnQty     | effDate                          | referencePriceAmt | loyaltyFlag   | labelCode     | untFtrAm      | untPrcSizeCd  | untOvdCd      | referenceNFor | easCd         | promoEffectiveDate | promoExpirationDate | effDate       | itemId          | linkedOffer     | percentOffItems | centsOffAmount | timestamp                                           |
      | 'DELETE_PRICE_INFO'                 | '2024110500000' | '014'         | '00406'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                    | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent' | '#notpresent'   | '#notpresent'   | '#notpresent'   | '#notpresent'  | '#notpresent'                                       |
      | 'UPSERT_PRICE_INFO'                 | '2024110500000' | '#notpresent' | '#notpresent' | 10.00         | 1             | null          | parser.getDate("MM/dd/yyyy", -1) | '0.0'             | null          | '#notpresent' | 0             | null          | null          | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent' | '#notpresent'   | '#notpresent'   | '#notpresent'   | '#notpresent'  | '#notpresent'                                       |
      | 'INSERT_PERCENTOFF_BY_LINKED_OFFER' | '#notpresent'   | '014'         | '00406'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                    | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent' | '2024110500000' | '0010000018372' | '0.50'          | '#notpresent'  | parser.getDate("yyyy-MM-dd", -2) + "T19:51:50.311Z" |
    Given def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info = payloads_array[0]
    * def upsert_price_info = payloads_array[1]
    * def epc_insert_percentoff_by_linked_offer = payloads_array[2]

    * def type = 'STORE_PRICE_UPDATE_EVENT'
    * def pos_type = upsert_price_info.eventHeader.type
    * def upc = upsert_price_info.upc
    * def division = upsert_price_info.division
    * def store = upsert_price_info.store
    * def effective_date = parser.parseDate(upsert_price_info.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, upsert_price_info] })
    #Produce epc
    * karate.call(epc_feature_path + 'epc.feature', epc_insert_percentoff_by_linked_offer);

    #Get facility id
    And def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate store_prices record in table
    * def effective_date_tmp = effective_date + "T00:00:00Z"
    And def store_prices_row = karate.call(cassandra_path + '@select_store_prices', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp}).store_prices_row

    Then match store_prices_row.item_id == upc
    And match store_prices_row.coupon_type_cd == ""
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
    And match store_prices_row.epc_regular_effective_ts == "null"
    And match store_prices_row.epc_regular_equalized_price_amt == "null"
    And match store_prices_row.epc_regular_equalized_price_denomination == "null"
    And match store_prices_row.epc_regular_equalized_price_unit == "null"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == "null"
    And match store_prices_row.epc_regular_price_amt == "null"
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.epc_type_txt == ""
    And match store_prices_row.event_type_cd == "STORE_PRICE_UPDATE_EVENT"

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call(test_data_generator_path, { events: [delete_price_info] })

  @regression
  Scenario: Validate 'INSERT_LINKED_OFFER' not applied if 'INSERT_LINKED_OFFER' event missing
    * table events
      | event                 | upc             | division      | store         | regularPrice  | regularNFor   | effDate                          | maxCpnQty     | cpnNo         | referencePriceAmt | loyaltyFlag   | labelCode     | untFtrAm      | untPrcSizeCd  | untOvdCd      | referenceNFor | easCd         | promoEffectiveDate | promoExpirationDate | effDate       | itemId          | linkedOffer     | percentOffItems | centsOffAmount | timestamp                                           |
      | 'DELETE_PRICE_INFO'   | '2024110500001' | '014'         | '00406'       | '#notpresent' | '#notpresent' | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent' | '#notpresent'   | '#notpresent'   | '#notpresent'   | '#notpresent'  | '#notpresent'                                       |
      | 'UPSERT_PRICE_INFO'   | '2024110500001' | '#notpresent' | '#notpresent' | 15.70         | 1             | parser.getDate("MM/dd/yyyy", -1) | null          | '#notpresent' | '0.0'             | null          | '#notpresent' | 0             | null          | null          | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent' | '#notpresent'   | '#notpresent'   | '#notpresent'   | '#notpresent'  | '#notpresent'                                       |
      | 'INSERT_LINKED_OFFER' | '#notpresent'   | '014'         | '00406'       | '#notpresent' | '#notpresent' | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent' | '2024110500001' | '0010000089898' | '#notpresent'   | '#notpresent'  | parser.getDate("yyyy-MM-dd", -2) + "T19:51:50.311Z" |
    Given def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info = payloads_array[0]
    * def upsert_price_info = payloads_array[1]
    * def epc_insert_linked_offer = payloads_array[2]

    * def type = 'STORE_PRICE_UPDATE_EVENT'
    * def pos_type = upsert_price_info.eventHeader.type
    * def upc = upsert_price_info.upc
    * def division = upsert_price_info.division
    * def store = upsert_price_info.store
    * def effective_date = parser.parseDate(upsert_price_info.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, upsert_price_info] })
    #Produce epc
    * karate.call(epc_feature_path + 'epc.feature', epc_insert_linked_offer);

    #Get facility id
    And def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate store_prices record in table
    * def effective_date_tmp = effective_date + "T00:00:00Z"
    And def store_prices_row = karate.call(cassandra_path + '@select_store_prices', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp}).store_prices_row

    Then match store_prices_row.item_id == upc
    And match store_prices_row.coupon_type_cd == ""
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
    And match store_prices_row.epc_regular_effective_ts == "null"
    And match store_prices_row.epc_regular_equalized_price_amt == "null"
    And match store_prices_row.epc_regular_equalized_price_denomination == "null"
    And match store_prices_row.epc_regular_equalized_price_unit == "null"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == "null"
    And match store_prices_row.epc_regular_price_amt == "null"
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.epc_type_txt == ""
    And match store_prices_row.event_type_cd == "STORE_PRICE_UPDATE_EVENT"

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call(test_data_generator_path, { events: [delete_price_info] })

  @regression
  Scenario: Validate event "INSERT_CENTSOFF_BY_LINKED_OFFER" with invalid store
    * table events
      | event                             | upc             | division      | store         | regularPrice  | regularNFor   | maxCpnQty     | referencePriceAmt | untFtrAm      | untPrcSizeCd  | untOvdCd      | itemId          | linkedOffer   | centsOffAmount | cpurKma       | cpurDiv       | cpurCoupon      | cpurEffDate                      | cpurExpDate                     | cpurRedPrice1 | cpurRedQty    | cpurCouponType | effDate                          | timestamp                                           |
      | 'DELETE_PRICE_INFO'               | '2024110500002' | '014'         | '00406'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent'                    | '#notpresent'                                       |
      | 'LINKED_OFFER_DELETE_DETAILS'     | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'  | '014'         | '014'         | '0010000019358' | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent'                    | '#notpresent'                                       |
      | 'LINKED_OFFER_UPSERT_DETAILS'     | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'  | '014'         | '014'         | '0010000019358' | parser.getDate("yyy-MM-dd", -15) | parser.getDate("yyy-MM-dd", 30) | 14.99         | 1             | 'N'            | '#notpresent'                    | '#notpresent'                                       |
      | 'UPSERT_PRICE_INFO'               | '2024110500002' | '#notpresent' | '#notpresent' | 15.70         | 1             | null          | '0.0'             | 0             | null          | null          | '#notpresent'   | '#notpresent' | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent'  | parser.getDate("MM/dd/yyyy", -1) | parser.getDate("yyyy-MM-dd", -2) + "T19:51:50.311Z" |
      | 'INSERT_LINKED_OFFER'             | '#notpresent'   | '014'         | '00406'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '2024110500002' | '19358'       | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent'                    | '#notpresent'                                       |
      | 'INSERT_CENTSOFF_BY_LINKED_OFFER' | '#notpresent'   | '014'         | '004067'      | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '19358'       | 0.9            | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent'                    | '#notpresent'                                       |
    Given def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info = payloads_array[0]
    * def delete_linked_offer = payloads_array[1]
    * def upsert_linked_offer = payloads_array[2]
    * def upsert_price_info = payloads_array[3]
    * def epc_insert_linked_offer = payloads_array[4]
    * def epc_insert_centsoff_by_linked_offer = payloads_array[5]

    * def type = epc_insert_linked_offer.emergencyPriceChanges[0].eventType
    * def pos_type = upsert_price_info.eventHeader.type
    * def upc = upsert_price_info.upc
    * def division = upsert_price_info.division
    * def store = upsert_price_info.store
    * def effective_date = parser.parseDate(upsert_price_info.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def regular_price = upsert_price_info.regularPrice
    * def regular_nfor = upsert_price_info.regularNFor
    * def linked_offer_cd = epc_insert_linked_offer.emergencyPriceChanges[0].linkedOffer
    * def linked_offer_cd_13_digits = '00100000' + linked_offer_cd
    * def coupon_type_cd = upsert_linked_offer.cpurCouponType
    * def epc_promo_effective = parser.parseDate(epc_insert_linked_offer.emergencyPriceChanges[0].timestamp, "yyyy-MM-dd")
    * def promo_expiration_date = upsert_linked_offer.cpurExpDate
    * def cpurRedPrice1 = +upsert_linked_offer.cpurRedPrice1
    * def cpurRedQty = upsert_linked_offer.cpurRedQty

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_linked_offer, upsert_linked_offer, upsert_price_info, epc_insert_linked_offer] })
    #Produce epc
    * karate.call(epc_feature_path + 'epc.feature', epc_insert_centsoff_by_linked_offer);

    #Get facility id
    And def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate store_prices record in table
    * def effective_date_tmp = effective_date + "T00:00:00Z"
    And def store_prices_row = karate.call(cassandra_path + '@select_store_prices', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp}).store_prices_row

    Then match store_prices_row.item_id == upc
    And match store_prices_row.coupon_type_cd == coupon_type_cd
    And match store_prices_row.cents_off_amt == 0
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
    And match store_prices_row.epc_promo_equalized_price_amt == 0.0
    And match store_prices_row.epc_promo_equalized_price_denomination == "CENT"
    And match store_prices_row.epc_promo_equalized_price_unit == "PER EACH"
    * def promo_epc_expirarion_date = parser.parseDate(store_prices_row.epc_promo_expiration_ts, "yyyy-MM-dd")
    And match promo_epc_expirarion_date == promo_expiration_date
    And match store_prices_row.epc_promo_nfor_cnt == cpurRedQty
    And match store_prices_row.epc_promo_price_amt == cpurRedPrice1
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    * def actual_epc_effective_date = parser.parseDate(store_prices_row.epc_regular_effective_ts, "yyyy-MM-dd")
    And match actual_epc_effective_date == effective_date
    And match store_prices_row.epc_regular_equalized_price_amt == 0.0
    And match store_prices_row.epc_regular_equalized_price_denomination == "CENT"
    And match store_prices_row.epc_regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == regular_nfor
    And match store_prices_row.epc_regular_price_amt == regular_price
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.event_type_cd == type

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_linked_offer] })

  @regression
  Scenario: Validate event "INSERT_REGULAR" is not applied when negative regular price
    * table events
      | event               | upc             | division      | store         | regularPrice  | regularNFor   | promoPrice    | promoNFor     | maxCpnQty     | cpnNo         | referencePriceAmt | loyaltyFlag   | labelCode     | untFtrAm      | untPrcSizeCd  | untOvdCd      | referenceNFor | easCd         | promoEffectiveDate | promoExpirationDate | effDate                          | itemId          | linkedOffer   | percentOffItems | centsOffAmount | timestamp                                           |
      | 'DELETE_PRICE_INFO' | '2024110500003' | '014'         | '00406'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent'                    | '#notpresent'   | '#notpresent' | '#notpresent'   | '#notpresent'  | '#notpresent'                                       |
      | 'UPSERT_PRICE_INFO' | '2024110500003' | '#notpresent' | '#notpresent' | 22.95         | 1             | '#notpresent' | '#notpresent' | null          | '#notpresent' | '0.0'             | null          | 'R018'        | 0             | null          | null          | 5             | '#notpresent' | '#notpresent'      | '#notpresent'       | parser.getDate("MM/dd/yyyy", -1) | '#notpresent'   | '#notpresent' | '#notpresent'   | '#notpresent'  | '#notpresent'                                       |
      | 'INSERT_REGULAR'    | '#notpresent'   | '014'         | '00406'       | -19.50        | 2             | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent'                    | '2024110500003' | '#notpresent' | '#notpresent'   | '#notpresent'  | parser.getDate("yyyy-MM-dd", -2) + "T19:51:50.311Z" |
    Given def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info = payloads_array[0]
    * def upsert_price_info = payloads_array[1]
    * def epc_insert_regular = payloads_array[2]

    * def type = 'STORE_PRICE_UPDATE_EVENT'
    * def pos_type = upsert_price_info.eventHeader.type
    * def upc = upsert_price_info.upc
    * def division = upsert_price_info.division
    * def store = upsert_price_info.store
    * def effective_date = parser.parseDate(upsert_price_info.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, upsert_price_info] })
    #Produce epc
    * karate.call(epc_feature_path + 'epc.feature', epc_insert_regular);

    #Get facility id
    And def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate store_prices record in table
    * def effective_date_tmp = effective_date + "T00:00:00Z"
    And def store_prices_row = karate.call(cassandra_path + '@select_store_prices', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp}).store_prices_row

    Then match store_prices_row.item_id == upc
    And match store_prices_row.coupon_type_cd == ""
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
    And match store_prices_row.epc_regular_effective_ts == "null"
    And match store_prices_row.epc_regular_equalized_price_amt == "null"
    And match store_prices_row.epc_regular_equalized_price_denomination == "null"
    And match store_prices_row.epc_regular_equalized_price_unit == "null"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == "null"
    And match store_prices_row.epc_regular_price_amt == "null"
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.epc_type_txt == ""
    And match store_prices_row.event_type_cd == type

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call(test_data_generator_path, { events: [delete_price_info] })

  @regression
  Scenario: Validate event "INSERT_PROMO" is not applied if negative promoNFor
    * table events
      | event               | upc             | division      | store         | regularPrice  | regularNFor   | promoPrice    | promoNFor     | maxCpnQty     | cpnNo         | referencePriceAmt | loyaltyFlag   | labelCode     | untFtrAm      | untPrcSizeCd  | untOvdCd      | referenceNFor | promoExpirationDate              | effDate                          | itemId          | linkedOffer   | timestamp                                           |
      | 'DELETE_PRICE_INFO' | '2024110500004' | '014'         | '00406'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                    | '#notpresent'                    | '#notpresent'   | '#notpresent' | '#notpresent'                                       |
      | 'UPSERT_PRICE_INFO' | '2024110500004' | '#notpresent' | '#notpresent' | 10.75         | 1             | '#notpresent' | '#notpresent' | null          | '#notpresent' | '0.0'             | null          | 'R018'        | 0             | null          | null          | 1             | '#notpresent'                    | parser.getDate("MM/dd/yyyy", -1) | '#notpresent'   | '#notpresent' | '#notpresent'                                       |
      | 'INSERT_PROMO'      | '#notpresent'   | '014'         | '00406'       | '#notpresent' | '#notpresent' | 7.25          | -1            | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | parser.getDate("yyyy-MM-dd", 30) | '#notpresent'                    | '2024110500004' | '17208'       | parser.getDate("yyyy-MM-dd", -2) + "T19:51:50.311Z" |
    Given def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info = payloads_array[0]
    * def upsert_price_info = payloads_array[1]
    * def epc_insert_promo = payloads_array[2]

    * def type = 'STORE_PRICE_UPDATE_EVENT'
    * def pos_type = upsert_price_info.eventHeader.type
    * def upc = upsert_price_info.upc
    * def division = upsert_price_info.division
    * def store = upsert_price_info.store
    * def effective_date = parser.parseDate(upsert_price_info.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, upsert_price_info] })
    #Produce epc
    * karate.call(epc_feature_path + 'epc.feature', epc_insert_promo);

    #Get facility id
    And def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate store_prices record in table
    * def effective_date_tmp = effective_date + "T00:00:00Z"
    And def store_prices_row = karate.call(cassandra_path + '@select_store_prices', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp}).store_prices_row

    Then match store_prices_row.item_id == upc
    And match store_prices_row.coupon_type_cd == ""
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
    And match store_prices_row.epc_regular_effective_ts == "null"
    And match store_prices_row.epc_regular_equalized_price_amt == "null"
    And match store_prices_row.epc_regular_equalized_price_denomination == "null"
    And match store_prices_row.epc_regular_equalized_price_unit == "null"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == "null"
    And match store_prices_row.epc_regular_price_amt == "null"
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.epc_type_txt == ""
    And match store_prices_row.event_type_cd == "STORE_PRICE_UPDATE_EVENT"

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call(test_data_generator_path, { events: [delete_price_info] })

  @regression
  Scenario: Validate event "INSERT_REGULAR_BY_LINKED_OFFER" isn't applied if negative regularNFor
    * table events
      | event                            | upc             | division      | store         | regularPrice  | regularNFor   | maxCpnQty     | referencePriceAmt | loyaltyFlag   | untFtrAm      | untPrcSizeCd  | untOvdCd      | itemId          | linkedOffer   | cpurKma       | cpurDiv       | cpurCoupon      | cpurEffDate                      | cpurExpDate                     | cpurRedPrice1 | cpurRedQty    | cpurCouponType | effDate                          | timestamp                                           |
      | 'DELETE_PRICE_INFO'              | '2024110500005' | '014'         | '00406'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent'                    | '#notpresent'                                       |
      | 'LINKED_OFFER_DELETE_DETAILS'    | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '014'         | '014'         | '0010000028250' | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent'                    | '#notpresent'                                       |
      | 'LINKED_OFFER_UPSERT_DETAILS'    | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '014'         | '014'         | '0010000028250' | parser.getDate("yyy-MM-dd", -15) | parser.getDate("yyy-MM-dd", 30) | 14.99         | 1             | 'N'            | '#notpresent'                    | '#notpresent'                                       |
      | 'UPSERT_PRICE_INFO'              | '2024110500005' | '#notpresent' | '#notpresent' | 25.00         | 1             | null          | '0.0'             | null          | 0             | null          | null          | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent'  | parser.getDate("MM/dd/yyyy", -1) | '#notpresent'                                       |
      | 'INSERT_LINKED_OFFER'            | '#notpresent'   | '014'         | '00406'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '2024110500005' | '28250'       | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent'                    | '#notpresent'                                       |
      | 'INSERT_REGULAR_BY_LINKED_OFFER' | '#notpresent'   | '014'         | '00406'       | 52.00         | -2            | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '2024110500005' | '28250'       | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent'                    | parser.getDate("yyyy-MM-dd", -2) + "T19:51:50.311Z" |
    Given def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info = payloads_array[0]
    * def delete_linked_offer = payloads_array[1]
    * def upsert_linked_offer = payloads_array[2]
    * def upsert_price_info = payloads_array[3]
    * def epc_insert_linked_offer = payloads_array[4]
    * def epc_insert_regular_by_linked_offer = payloads_array[5]

    * def type = epc_insert_linked_offer.emergencyPriceChanges[0].eventType
    * def pos_type = upsert_price_info.eventHeader.type
    * def upc = upsert_price_info.upc
    * def division = upsert_price_info.division
    * def store = upsert_price_info.store
    * def effective_date = parser.parseDate(upsert_price_info.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def regular_price = upsert_price_info.regularPrice
    * def regular_nfor = upsert_price_info.regularNFor
    * def linked_offer_cd = epc_insert_linked_offer.emergencyPriceChanges[0].linkedOffer
    * def linked_offer_cd_13_digits = '00100000' + linked_offer_cd
    * def coupon_type_cd = upsert_linked_offer.cpurCouponType
    * def epc_promo_effective = parser.parseDate(epc_insert_linked_offer.emergencyPriceChanges[0].timestamp, "yyyy-MM-dd")
    * def promo_expiration_date = upsert_linked_offer.cpurExpDate
    * def cpurRedPrice1 = +upsert_linked_offer.cpurRedPrice1
    * def cpurRedQty = upsert_linked_offer.cpurRedQty

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_linked_offer, upsert_linked_offer, upsert_price_info, epc_insert_linked_offer] })
    #Produce epc
    * karate.call(epc_feature_path + 'epc.feature', epc_insert_regular_by_linked_offer);

    #Get facility id
    And def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate store_prices record in table
    * def effective_date_tmp = effective_date + "T00:00:00Z"
    And def store_prices_row = karate.call(cassandra_path + '@select_store_prices', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp}).store_prices_row

    Then match store_prices_row.item_id == upc
    And match store_prices_row.coupon_type_cd == coupon_type_cd
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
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
    And match promo_epc_expirarion_date == promo_expiration_date
    And match store_prices_row.epc_promo_nfor_cnt == cpurRedQty
    And match store_prices_row.epc_promo_price_amt == cpurRedPrice1
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    * def actual_epc_effective_date = parser.parseDate(store_prices_row.epc_regular_effective_ts, "yyyy-MM-dd")
    And match actual_epc_effective_date == effective_date
    And match store_prices_row.epc_regular_equalized_price_amt == 0.0
    And match store_prices_row.epc_regular_equalized_price_denomination == "CENT"
    And match store_prices_row.epc_regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == regular_nfor
    And match store_prices_row.epc_regular_price_amt == regular_price
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.event_type_cd == type

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_linked_offer] })

  @regression
  Scenario: Validate event "INSERT_REGULAR_WITH_PROMO_DELETE" isn't applied if negative regularNFor in the request
    * table events
      | event                              | upc             | division      | store         | regularPrice  | regularNFor   | maxCpnQty     | referencePriceAmt | loyaltyFlag   | untFtrAm      | untPrcSizeCd  | untOvdCd      | itemId          | linkedOffer   | cpurKma       | cpurDiv       | cpurCoupon      | cpurEffDate                      | cpurExpDate                     | cpurRedPrice1 | cpurRedQty    | cpurCouponType | timestamp                                           | effDate                          |
      | 'DELETE_PRICE_INFO'                | '2024110500006' | '014'         | '00406'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent'                                       | '#notpresent'                    |
      | 'LINKED_OFFER_DELETE_DETAILS'      | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '014'         | '014'         | '0010000028251' | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent'                                       | '#notpresent'                    |
      | 'LINKED_OFFER_UPSERT_DETAILS'      | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '014'         | '014'         | '0010000028251' | parser.getDate("yyy-MM-dd", -15) | parser.getDate("yyy-MM-dd", 30) | 14.99         | 1             | 'N'            | '#notpresent'                                       | '#notpresent'                    |
      | 'UPSERT_PRICE_INFO'                | '2024110500006' | '#notpresent' | '#notpresent' | 12.00         | 1             | null          | '0.0'             | null          | 0             | null          | null          | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent'                                       | parser.getDate("MM/dd/yyyy", -1) |
      | 'INSERT_LINKED_OFFER'              | '#notpresent'   | '014'         | '00406'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '2024110500006' | '28251'       | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent'                                       | '#notpresent'                    |
      | 'INSERT_REGULAR_WITH_PROMO_DELETE' | '#notpresent'   | '014'         | '00406'       | 'null'        | 1             | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '2024110500006' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent'  | parser.getDate("yyyy-MM-dd", -2) + "T19:51:50.311Z" | '#notpresent'                    |
    Given def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info = payloads_array[0]
    * def delete_linked_offer = payloads_array[1]
    * def upsert_linked_offer = payloads_array[2]
    * def upsert_price_info = payloads_array[3]
    * def epc_insert_linked_offer = payloads_array[4]
    * def epc_insert_regular_with_promo_delete = payloads_array[5]

    * def type = epc_insert_linked_offer.emergencyPriceChanges[0].eventType
    * def pos_type = upsert_price_info.eventHeader.type
    * def upc = upsert_price_info.upc
    * def division = upsert_price_info.division
    * def store = upsert_price_info.store
    * def effective_date = parser.parseDate(upsert_price_info.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def regular_price = upsert_price_info.regularPrice
    * def regular_nfor = upsert_price_info.regularNFor
    * def linked_offer_cd = epc_insert_linked_offer.emergencyPriceChanges[0].linkedOffer
    * def linked_offer_cd_13_digits = '00100000' + linked_offer_cd
    * def coupon_type_cd = upsert_linked_offer.cpurCouponType
    * def epc_promo_effective = parser.parseDate(epc_insert_linked_offer.emergencyPriceChanges[0].timestamp, "yyyy-MM-dd")
    * def promo_expiration_date = upsert_linked_offer.cpurExpDate
    * def cpurRedPrice1 = +upsert_linked_offer.cpurRedPrice1
    * def cpurRedQty = upsert_linked_offer.cpurRedQty

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_linked_offer, upsert_linked_offer, upsert_price_info, epc_insert_linked_offer] })
    #Produce epc
    * karate.call(epc_feature_path + 'epc.feature', epc_insert_regular_with_promo_delete);

    #Get facility id
    And def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate store_prices record in table
    * def effective_date_tmp = effective_date + "T00:00:00Z"
    And def store_prices_row = karate.call(cassandra_path + '@select_store_prices', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp}).store_prices_row

    Then match store_prices_row.item_id == upc
    And match store_prices_row.coupon_type_cd == coupon_type_cd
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
    And match promo_epc_expirarion_date == promo_expiration_date
    And match store_prices_row.epc_promo_nfor_cnt == cpurRedQty
    And match store_prices_row.epc_promo_price_amt == cpurRedPrice1
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    * def actual_epc_effective_date = parser.parseDate(store_prices_row.epc_regular_effective_ts, "yyyy-MM-dd")
    And match actual_epc_effective_date == effective_date
    And match store_prices_row.epc_regular_equalized_price_amt == 0.0
    And match store_prices_row.epc_regular_equalized_price_denomination == "CENT"
    And match store_prices_row.epc_regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == regular_nfor
    And match store_prices_row.epc_regular_price_amt == regular_price
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.event_type_cd == type

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_linked_offer] })

  @regression
  Scenario: Validate event "DELETE_PROMO" isn't applied if null store
    * table events
      | event                         | upc             | division      | store         | regularPrice  | regularNFor   | maxCpnQty     | referencePriceAmt | loyaltyFlag   | untFtrAm      | untPrcSizeCd  | untOvdCd      | itemId          | linkedOffer   | cpurKma       | cpurDiv       | cpurCoupon      | cpurEffDate                      | cpurExpDate                     | cpurRedPrice1 | cpurRedQty    | cpurCouponType | timestamp                                           | effDate                          |
      | 'DELETE_PRICE_INFO'           | '2024110500007' | '014'         | '00406'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent'                                       | '#notpresent'                    |
      | 'LINKED_OFFER_DELETE_DETAILS' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '014'         | '014'         | '0010000028252' | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent'                                       | '#notpresent'                    |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '014'         | '014'         | '0010000028252' | parser.getDate("yyy-MM-dd", -15) | parser.getDate("yyy-MM-dd", 30) | 14.99         | 1             | 'N'            | '#notpresent'                                       | '#notpresent'                    |
      | 'UPSERT_PRICE_INFO'           | '2024110500007' | '#notpresent' | '#notpresent' | 12.00         | 1             | null          | '0.0'             | null          | 0             | null          | null          | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent'                                       | parser.getDate("MM/dd/yyyy", -1) |
      | 'INSERT_LINKED_OFFER'         | '#notpresent'   | '014'         | '00406'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '2024110500007' | '28252'       | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent'  | '#notpresent'                                       | '#notpresent'                    |
      | 'DELETE_PROMO'                | '#notpresent'   | '014'         | 'null'        | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '2024110500007' | '00100000'    | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'                   | '#notpresent' | '#notpresent' | '#notpresent'  | parser.getDate("yyyy-MM-dd", -2) + "T19:51:50.311Z" | '#notpresent'                    |
    Given def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info = payloads_array[0]
    * def delete_linked_offer = payloads_array[1]
    * def upsert_linked_offer = payloads_array[2]
    * def upsert_price_info = payloads_array[3]
    * def epc_insert_linked_offer = payloads_array[4]
    * def epc_insert_promo = payloads_array[5]

    * def type = epc_insert_linked_offer.emergencyPriceChanges[0].eventType
    * def pos_type = upsert_price_info.eventHeader.type
    * def upc = upsert_price_info.upc
    * def division = upsert_price_info.division
    * def store = upsert_price_info.store
    * def effective_date = parser.parseDate(upsert_price_info.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def regular_price = upsert_price_info.regularPrice
    * def regular_nfor = upsert_price_info.regularNFor
    * def linked_offer_cd = epc_insert_linked_offer.emergencyPriceChanges[0].linkedOffer
    * def linked_offer_cd_13_digits = '00100000' + linked_offer_cd
    * def coupon_type_cd = upsert_linked_offer.cpurCouponType
    * def epc_promo_effective = parser.parseDate(epc_insert_linked_offer.emergencyPriceChanges[0].timestamp, "yyyy-MM-dd")
    * def promo_expiration_date = upsert_linked_offer.cpurExpDate
    * def cpurRedPrice1 = +upsert_linked_offer.cpurRedPrice1
    * def cpurRedQty = upsert_linked_offer.cpurRedQty

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_linked_offer, upsert_linked_offer, upsert_price_info, epc_insert_linked_offer] })
    #Produce epc
    * karate.call(epc_feature_path + 'epc.feature', epc_insert_promo);

    #Get facility id
    And def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate store_prices record in table
    * def effective_date_tmp = effective_date + "T00:00:00Z"
    And def store_prices_row = karate.call(cassandra_path + '@select_store_prices', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp}).store_prices_row

    Then match store_prices_row.item_id == upc
    And match store_prices_row.coupon_type_cd == coupon_type_cd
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
    And match promo_epc_expirarion_date == promo_expiration_date
    And match store_prices_row.epc_promo_nfor_cnt == cpurRedQty
    And match store_prices_row.epc_promo_price_amt == cpurRedPrice1
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    * def actual_epc_effective_date = parser.parseDate(store_prices_row.epc_regular_effective_ts, "yyyy-MM-dd")
    And match actual_epc_effective_date == effective_date
    And match store_prices_row.epc_regular_equalized_price_amt == 0.0
    And match store_prices_row.epc_regular_equalized_price_denomination == "CENT"
    And match store_prices_row.epc_regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == regular_nfor
    And match store_prices_row.epc_regular_price_amt == regular_price
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.event_type_cd == type

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_linked_offer] })

