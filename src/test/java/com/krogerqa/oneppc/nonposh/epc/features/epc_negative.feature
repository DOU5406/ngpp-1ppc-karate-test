Feature: Negative test cases for EPC
  Background:
    * configure ssl = true
    * def cassandra_utility = Java.type('com.krogerqa.oneppc.utils.CassandraUtility')
    * def cassandra_session = cassandra_utility.getCassandraSession( cassandra_db_host, 9042, cassandra_db_name,  cassandra_db_user,  cassandra_db_password )
    * def Json_Assert = Java.type('com.krogerqa.karatecentral.utilities.jsonXAssert')
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def testUtility = Java.type('com.krogerqa.oneppc.utils.TestUtility')

    * table events
      | event                               | upc             | division      | store         | regularPrice | regularNFor   | promoPrice    | promoNFor     | maxCpnQty     | cpnNo           | referencePriceAmt | loyaltyFlag   | labelCode     | untFtrAm      | untPrcSizeCd  | untOvdCd      | referenceNFor | easCd         | promoEffectiveDate | promoExpirationDate  | effDate       | itemId           | linkedOffer     | percentOffItems | centsOffAmount | timestamp                  |
      | 'UPSERT_PRICE_INFO'                 | '2024110500000' | '#notpresent' | '#notpresent' | 10.00        | 1             | '#notpresent' | '#notpresent' | null          | '#notpresent'   | '0.0'             | null          | '#notpresent' | 0             | null          | null          | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '#notpresent'    | '#notpresent'   | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_PERCENTOFF_BY_LINKED_OFFER' | '#notpresent'   | '014'         | '00406'       | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '2024110500000'  | '0010000018372' | '0.50'          | '#notpresent'  | '#notpresent'              |
      | 'UPSERT_PRICE_INFO'                 | '2024110500001' | '#notpresent' | '#notpresent' | 15.70        | 1             | '#notpresent' | '#notpresent' | null          | '#notpresent'   | '0.0'             | null          | '#notpresent' | 0             | null          | null          | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '#notpresent'    | '#notpresent'   | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_LINKED_OFFER'               | '#notpresent'   | '014'         | '00406'       | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '2024110500001'  | '0010000089898' | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'UPSERT_PRICE_INFO'                 | '2024110500002' | '#notpresent' | '#notpresent' | 15.70        | 1             | '#notpresent' | '#notpresent' | null          | '#notpresent'   | '0.0'             | null          | '#notpresent' | 0             | null          | null          | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '#notpresent'    | '#notpresent'   | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_LINKED_OFFER'               | '#notpresent'   | '014'         | '00406'       | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '2024110500002'  | '0060000019358' | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_CENTSOFF_BY_LINKED_OFFER'   | '#notpresent'   | '014'         | '004067'      | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '#notpresent'    | '0060000019358' | '#notpresent'   |  0.9           | '#notpresent'              |
      | 'UPSERT_PRICE_INFO'                 | '2024110500003' | '#notpresent' | '#notpresent' | 22.95        | 1             | '#notpresent' | '#notpresent' | null          | '#notpresent'   | '0.0'             | null          | 'R018'        | 0             | null          | null          | 5             | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '#notpresent'    | '#notpresent'   | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_REGULAR'                    | '#notpresent'   | '014'         | '00406'       | -19.50       | 2             | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '2024110500003'  | '#notpresent'   | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'UPSERT_PRICE_INFO'                 | '2024110500004' | '#notpresent' | '#notpresent' | 10.75        | 1             | '#notpresent' | '#notpresent' | null          | '#notpresent'   | '0.0'             | null          | 'R018'        | 0             | null          | null          | 1             | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '#notpresent'    | '#notpresent'   | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_PROMO'                      | '#notpresent'   | '014'         | '00406'       | '#notpresent'| '#notpresent' | 7.25          | -1            | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '2024-12-31'         | '#notpresent' | '2024110500004'  | '17208'         | '#notpresent'   | '#notpresent'  | "2024-10-20T09:50:59.215Z" |
      | 'UPSERT_PRICE_INFO'                 | '2024110500005' | '#notpresent' | '#notpresent' | 25.00        | 1             | '#notpresent' | '#notpresent' | null          | '#notpresent'   | '0.0'             | null          | '#notpresent' | 0             | null          | null          | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '#notpresent'    | '#notpresent'   | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_LINKED_OFFER'               | '#notpresent'   | '014'         | '00406'       | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '2024110500005'  | '0010000028250' | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_REGULAR_BY_LINKED_OFFER'    | '#notpresent'   | '014'         | '00406'       | 52.00        | -2            | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '2024110500005'  | '0010000028250' | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'UPSERT_PRICE_INFO'                 | '2024110500006' | '#notpresent' | '#notpresent' | 12.00        | 1             | '#notpresent' | '#notpresent' | null          | '#notpresent'   | '0.0'             | null          | '#notpresent' | 0             | null          | null          | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '#notpresent'    | '#notpresent'   | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_LINKED_OFFER'               | '#notpresent'   | '014'         | '00406'       | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '2024110500006'  | '0010000028250' | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_REGULAR_WITH_PROMO_DELETE'  | '#notpresent'   | '014'         | '00406'       | 'null'       | 1             | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '2024110500006'  | '#notpresent'   | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'UPSERT_PRICE_INFO'                 | '2024110500007' | '#notpresent' | '#notpresent' | 12.00        | 1             | '#notpresent' | '#notpresent' | null          | '#notpresent'   | '0.0'             | null          | '#notpresent' | 0             | null          | null          | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '#notpresent'    | '#notpresent'   | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_LINKED_OFFER'               | '#notpresent'   | '014'         | '00406'       | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '2024110500007'  | '0010000028250' | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'DELETE_PROMO'                      | '#notpresent'   | '014'         | 'null'       | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent' | '2024110500007'  | '00100000'      | '#notpresent'   | '#notpresent'  | '#notpresent'              |

    * def payloads_array = karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature@test_data_generator', { data: { events: events } }).final_payloads

  @regression
  Scenario: Validate 'INSERT_PERCENTOFF_BY_LINKED_OFFER' is not applied to the item in case we didn't send an 'INSERT_LINKED_OFFER' event before it.

    * def upc = '2024110500000'
    * def division = payloads_array[0].division
    * def store = payloads_array[0].store

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[0])

    #Produce epc's INSERT_CENTSOFF_BY_LINKED_OFFER in desp
    * def response =  karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[1])

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Validate record was successfully inserted into store_prices table
    * def db_rs = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def value = '2024-01-10T00:00:00Z'
    * def store_prices_row = karate.eval(db_rs).filter(row => row.effective_date == value)[0]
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
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

  @regression
  Scenario: Validate 'INSERT_LINKED_OFFER' is not applied to the item if we send a non-valid linkedOffer.

    * def upc = '2024110500001'
    * def division = payloads_array[2].division
    * def store = payloads_array[2].store

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[2])

    #Produce epc's INSERT_CENTSOFF_BY_LINKED_OFFER in desp
    * def response =  karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[3])

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Validate record was successfully inserted into store_prices table
    * def db_rs = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def value = '2024-01-10T00:00:00Z'
    * def store_prices_row = karate.eval(db_rs).filter(row => row.effective_date == value)[0]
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
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

  @regression
  Scenario: Validate event type "INSERT_CENTSOFF_BY_LINKED_OFFER" is not applied to the item if we send an invalid storeID in the request..

    * def upc = '2024110500002'
    * def division = payloads_array[4].division
    * def store = payloads_array[4].store
    * def regular_price = payloads_array[4].regularPrice
    * def effective_date = parser.parseDate(payloads_array[4].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def linked_offer_cd = payloads_array[5].emergencyPriceChanges[0].linkedOffer
    * def epc_promo_effective = parser.parseDate(payloads_array[5].emergencyPriceChanges[0].timestamp, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")

    #Get linked offer from 'local_price_linked_offer_details_lkp' table
    * def linked_offer_details_lkp_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_local_price_linked_offer_details_lkp where division_id = '" + division + "' and linked_offer_cd = '" + linked_offer_cd + "';")
    * def linked_offer_details_lkp_row = get[0] linked_offer_details_lkp_list[0:]
    * def lo_expiration_date = parser.parseDate(linked_offer_details_lkp_row.expiration_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    * def coupon_type_cd = linked_offer_details_lkp_row.coupon_type_cd
    * def lo_reduced_qty = linked_offer_details_lkp_row.reduced_qty_cnt
    * def lo_cents_off_amt = linked_offer_details_lkp_row.cents_off_amt

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[4])

    #Produce epc's INSERT_LINKED_OFFER in desp
    * def response =  karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[5])

    #Produce epc's INSERT_CENTSOFF_BY_LINKED_OFFER in desp
    * def response =  karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[6])

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Validate record was successfully inserted into store_prices table
    * def db_rs = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def value = '2024-01-10T00:00:00Z'
    * def store_prices_row = karate.eval(db_rs).filter(row => row.effective_date == value)[0]
    Then match store_prices_row.item_id == upc
    And match store_prices_row.coupon_type_cd == coupon_type_cd
    And match store_prices_row.cents_off_amt == lo_cents_off_amt
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_regular_unit_price_amt == "null"
    And match store_prices_row.epc_default_promo_desc == "null"
    And match store_prices_row.epc_display_template_txt == "WhiteTag"
    And match store_prices_row.epc_linked_offer_cd == linked_offer_cd
    And match store_prices_row.epc_loyalty_flg == "null"
    And match store_prices_row.epc_promo_default_description == "null"
    * def promo_epc_effective_date = parser.parseDate(store_prices_row.epc_promo_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match promo_epc_effective_date == epc_promo_effective
    And match store_prices_row.epc_promo_equalized_price_amt == 0.0
    And match store_prices_row.epc_promo_equalized_price_denomination == "CENT"
    And match store_prices_row.epc_promo_equalized_price_unit == "PER EACH"
    * def promo_epc_expirarion_date = parser.parseDate(store_prices_row.epc_promo_expiration_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match promo_epc_expirarion_date == lo_expiration_date
    And match store_prices_row.epc_promo_nfor_cnt == lo_reduced_qty
    And match store_prices_row.epc_promo_price_amt == +(regular_price - lo_cents_off_amt).toFixed(1)
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    * def actual_epc_effective_date = parser.parseDate(store_prices_row.epc_regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_epc_effective_date == effective_date
    And match store_prices_row.epc_regular_equalized_price_amt == 0.0
    And match store_prices_row.epc_regular_equalized_price_denomination == "CENT"
    And match store_prices_row.epc_regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == payloads_array[4].regularNFor
    And match store_prices_row.epc_regular_price_amt == regular_price
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.event_type_cd == payloads_array[5].emergencyPriceChanges[0].eventType

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

  @regression
  Scenario: Validate event type "INSERT_REGULAR" is not applied if we send a negative regular price in the epc request.
    * def upc = '2024110500003'
    * def epc_nfor = 2
    * def division = payloads_array[7].division
    * def store = payloads_array[7].store
    * def effective_date = parser.parseDate(payloads_array[7].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[7])

    #Produce epc's INSERT_REGULAR in desp
    * def response =  karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[8])

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Validate record was successfully inserted into store_prices table
    * def db_rs = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def value = '2024-01-10T00:00:00Z'
    * def store_prices_row = karate.eval(db_rs).filter(row => row.effective_date == value)[0]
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
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})


  @regression
  Scenario: Validate event type "INSERT_PROMO" is not applied to the item if we send a negative promoNFor in the request.
    * def upc = '2024110500004'
    * def division = payloads_array[9].division
    * def store = payloads_array[9].store
    * def effective_date = parser.parseDate(payloads_array[9].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def epc_promo_effective = parser.parseDate(payloads_array[10].emergencyPriceChanges[0].timestamp, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    * def epc_promo_expiration = payloads_array[10].emergencyPriceChanges[0].promoExpirationDate

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[9])

    #Produce epc's INSERT_PROMO in desp
    * def response =  karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[10])

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Validate record was successfully inserted into store_prices table
    * def db_rs = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def value = '2024-01-10T00:00:00Z'
    * def store_prices_row = karate.eval(db_rs).filter(row => row.effective_date == value)[0]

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
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

  @regression
  Scenario: Validate event type "INSERT_REGULAR_BY_LINKED_OFFER" isn't applied if we send a negative regularNFor in the request.
    * def upc = '2024110500005'
    * def division = payloads_array[11].division
    * def store = payloads_array[11].store
    * def effective_date = parser.parseDate(payloads_array[11].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def linked_offer_cd = payloads_array[12].emergencyPriceChanges[0].linkedOffer

    #Get linked offer from 'local_price_linked_offer_details_lkp' table
    * def linked_offer_details_lkp_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_local_price_linked_offer_details_lkp where division_id = '" + division + "' and linked_offer_cd = '" + linked_offer_cd + "';")
    * def linked_offer_details_lkp_row = get[0] linked_offer_details_lkp_list[0:]
    * def lo_reduced_price = linked_offer_details_lkp_row.reduced_price_amt
    * def lo_reduced_qty = linked_offer_details_lkp_row.reduced_qty_cnt
    * def epc_promo_effective = parser.parseDate(payloads_array[5].emergencyPriceChanges[0].timestamp, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    * def lo_expiration_date = parser.parseDate(linked_offer_details_lkp_row.expiration_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")


    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[11])

    #Produce epc's INSERT_LINKED_OFFER in desp
    * def response =  karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[12])

    #Produce epc's INSERT_CENTSOFF_BY_LINKED_OFFER in desp
    * def response =  karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[13])

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Validate record was successfully inserted into store_prices table
    * def db_rs = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def value = '2024-01-10T00:00:00Z'
    * def store_prices_row = karate.eval(db_rs).filter(row => row.effective_date == value)[0]

    Then match store_prices_row.item_id == upc
    And match store_prices_row.coupon_type_cd == "N"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_regular_unit_price_amt == "null"
    And match store_prices_row.epc_default_promo_desc == "null"
    And match store_prices_row.epc_display_template_txt == "WhiteTag"
    And match store_prices_row.epc_linked_offer_cd == linked_offer_cd
    And match store_prices_row.epc_loyalty_flg == "null"
    And match store_prices_row.epc_promo_default_description == "null"
    * def promo_epc_effective_date = parser.parseDate(store_prices_row.epc_promo_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match promo_epc_effective_date == epc_promo_effective
    And match store_prices_row.epc_promo_equalized_price_amt == 0
    And match store_prices_row.epc_promo_equalized_price_denomination == "CENT"
    And match store_prices_row.epc_promo_equalized_price_unit == "PER EACH"
    * def promo_epc_expirarion_date = parser.parseDate(store_prices_row.epc_promo_expiration_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match promo_epc_expirarion_date == lo_expiration_date
    And match store_prices_row.epc_promo_nfor_cnt == lo_reduced_qty
    And match store_prices_row.epc_promo_price_amt == lo_reduced_price
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    * def actual_epc_effective_date = parser.parseDate(store_prices_row.epc_regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_epc_effective_date == effective_date
    And match store_prices_row.epc_regular_equalized_price_amt == 0.0
    And match store_prices_row.epc_regular_equalized_price_denomination == "CENT"
    And match store_prices_row.epc_regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == payloads_array[11].regularNFor
    And match store_prices_row.epc_regular_price_amt == payloads_array[11].regularPrice
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.event_type_cd == payloads_array[12].emergencyPriceChanges[0].eventType

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

  @regression
  Scenario: Validate event type "INSERT_REGULAR_WITH_PROMO_DELETE" isn't applied if we send a negative regularNFor in the request.

    * def upc = '2024110500006'
    * def division = payloads_array[14].division
    * def store = payloads_array[14].store
    * def effective_date = parser.parseDate(payloads_array[14].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def linked_offer_cd = payloads_array[15].emergencyPriceChanges[0].linkedOffer

    #Get linked offer from 'local_price_linked_offer_details_lkp' table
    * def linked_offer_details_lkp_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_local_price_linked_offer_details_lkp where division_id = '" + division + "' and linked_offer_cd = '" + linked_offer_cd + "';")
    * def linked_offer_details_lkp_row = get[0] linked_offer_details_lkp_list[0:]
    * def lo_reduced_price = linked_offer_details_lkp_row.reduced_price_amt
    * def lo_reduced_qty = linked_offer_details_lkp_row.reduced_qty_cnt
    * def epc_promo_effective = parser.parseDate(payloads_array[15].emergencyPriceChanges[0].timestamp, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    * def lo_expiration_date = parser.parseDate(linked_offer_details_lkp_row.expiration_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    * def coupon_type_cd = linked_offer_details_lkp_row.coupon_type_cd


    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[14])

    #Produce epc's INSERT_LINKED_OFFER in desp
    * def response =  karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[15])

    #Produce epc's INSERT_CENTSOFF_BY_LINKED_OFFER in desp
    * def response =  karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[16])

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Validate record was successfully inserted into store_prices table
    * def db_rs = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def value = '2024-01-10T00:00:00Z'
    * def store_prices_row = karate.eval(db_rs).filter(row => row.effective_date == value)[0]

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
    * def promo_epc_effective_date = parser.parseDate(store_prices_row.epc_promo_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match promo_epc_effective_date == epc_promo_effective
    And match store_prices_row.epc_promo_equalized_price_amt == 0
    And match store_prices_row.epc_promo_equalized_price_denomination == "CENT"
    And match store_prices_row.epc_promo_equalized_price_unit == "PER EACH"
    * def promo_epc_expirarion_date = parser.parseDate(store_prices_row.epc_promo_expiration_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match promo_epc_expirarion_date == lo_expiration_date
    And match store_prices_row.epc_promo_nfor_cnt == lo_reduced_qty
    And match store_prices_row.epc_promo_price_amt == lo_reduced_price
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    * def actual_epc_effective_date = parser.parseDate(store_prices_row.epc_regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_epc_effective_date == effective_date
    And match store_prices_row.epc_regular_equalized_price_amt == 0.0
    And match store_prices_row.epc_regular_equalized_price_denomination == "CENT"
    And match store_prices_row.epc_regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == payloads_array[14].regularNFor
    And match store_prices_row.epc_regular_price_amt == payloads_array[14].regularPrice
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.event_type_cd == payloads_array[15].emergencyPriceChanges[0].eventType

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

  @regression
  Scenario: Validate event type "DELETE_PROMO" isn't applied if we send a null store  in the request.

    * def upc = '2024110500007'
    * def division = payloads_array[17].division
    * def store = payloads_array[17].store
    * def effective_date = parser.parseDate(payloads_array[17].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def linked_offer_cd = payloads_array[18].emergencyPriceChanges[0].linkedOffer

    #Get linked offer from 'local_price_linked_offer_details_lkp' table
    * def linked_offer_details_lkp_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_local_price_linked_offer_details_lkp where division_id = '" + division + "' and linked_offer_cd = '" + linked_offer_cd + "';")
    * def linked_offer_details_lkp_row = get[0] linked_offer_details_lkp_list[0:]
    * def lo_reduced_price = linked_offer_details_lkp_row.reduced_price_amt
    * def lo_reduced_qty = linked_offer_details_lkp_row.reduced_qty_cnt
    * def epc_promo_effective = parser.parseDate(payloads_array[18].emergencyPriceChanges[0].timestamp, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    * def lo_expiration_date = parser.parseDate(linked_offer_details_lkp_row.expiration_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    * def coupon_type_cd = linked_offer_details_lkp_row.coupon_type_cd


    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[17])

    #Produce epc's INSERT_LINKED_OFFER in desp
    * def response =  karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[18])

    #Produce epc's INSERT_CENTSOFF_BY_LINKED_OFFER in desp
    * def response =  karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[19])

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Validate record was successfully inserted into store_prices table
    * def db_rs = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def value = '2024-01-10T00:00:00Z'
    * def store_prices_row = karate.eval(db_rs).filter(row => row.effective_date == value)[0]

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
    * def promo_epc_effective_date = parser.parseDate(store_prices_row.epc_promo_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match promo_epc_effective_date == epc_promo_effective
    And match store_prices_row.epc_promo_equalized_price_amt == 0
    And match store_prices_row.epc_promo_equalized_price_denomination == "CENT"
    And match store_prices_row.epc_promo_equalized_price_unit == "PER EACH"
    * def promo_epc_expirarion_date = parser.parseDate(store_prices_row.epc_promo_expiration_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match promo_epc_expirarion_date == lo_expiration_date
    And match store_prices_row.epc_promo_nfor_cnt == lo_reduced_qty
    And match store_prices_row.epc_promo_price_amt == lo_reduced_price
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    * def actual_epc_effective_date = parser.parseDate(store_prices_row.epc_regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_epc_effective_date == effective_date
    And match store_prices_row.epc_regular_equalized_price_amt == 0.0
    And match store_prices_row.epc_regular_equalized_price_denomination == "CENT"
    And match store_prices_row.epc_regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == payloads_array[17].regularNFor
    And match store_prices_row.epc_regular_price_amt == payloads_array[17].regularPrice
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.event_type_cd == payloads_array[18].emergencyPriceChanges[0].eventType

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

