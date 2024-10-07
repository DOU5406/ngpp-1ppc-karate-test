Feature: posh consumer
  Background:
    * configure ssl = true
    * def cassandra_utility = Java.type('com.krogerqa.oneppc.utils.CassandraUtility')
    * def cassandra_session = cassandra_utility.getCassandraSession( cassandra_db_host, 9042, cassandra_db_name,  cassandra_db_user,  cassandra_db_password )
    * def Json_Assert = Java.type('com.krogerqa.karatecentral.utilities.jsonXAssert')
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def testUtility = Java.type('com.krogerqa.oneppc.utils.TestUtility')


  @smoke @regression
  Scenario Outline: upsert_price_info and delete_price_info events for item on regular retail
    #Read and mock the test payload
    * def upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info_regular_retail_only.json')
    * set upsert_price_info_payload.upc = "9988774593001"
    * set upsert_price_info_payload.labelCode = 'R018'
    * set upsert_price_info_payload.regularPrice = '22.95'
    * set upsert_price_info_payload.untFtrAm = 0
    * set upsert_price_info_payload.untPrcSizeCd = null
    * set upsert_price_info_payload.untOvdCd = null
    * set upsert_price_info_payload.easCd = null
    * set upsert_price_info_payload.referenceNFor = 5

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def upc = upsert_price_info_payload.upc
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * print effective_date

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    * karate.call('<api-event-call>', upsert_price_info_payload)

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Validate store_prices record in table
    * def store_prices_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def store_prices_row = get[0] store_prices_list[?(@.effective_date == '2024-01-10T00:00:00Z')]
    * print store_prices_row
    Then match store_prices_row.item_id == upc
    * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match store_prices_row.average_weight_per_unit_vlu == "null"
    And match store_prices_row.buy_qty == "null"
    And match store_prices_row.calculated_promo_unit_price_amt == "null"
    And match store_prices_row.calculated_regular_unit_price_amt == "null"
    And match store_prices_row.coupon_type_cd == ""
    And match store_prices_row.default_promo_desc == "null"
    And match store_prices_row.display_template_txt == "WhiteTag"
    And match store_prices_row.e_vic_flag == "null"
    And match store_prices_row.electronic_article_surveillance_cd == "null"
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
    And match store_prices_row.event_type_cd == "<type-of-event>"
    And match store_prices_row.fee_links_cd == "0000"
    And match store_prices_row.fsa_flg == "<fsa_flg>"
    And match store_prices_row.get_qty == "null"
    And match store_prices_row.health_saving_account_flg == "null"
    And match store_prices_row.label_cd == "R018"
    And match store_prices_row.linked_offer_cd == ""
    And match store_prices_row.loyalty_flg == "null"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.pct_off_vlu == 0
    And match store_prices_row.price_required_flg == "N"
    And match store_prices_row.promo_default_description == "null"
    And match store_prices_row.promo_effective_ts == "null"
    And match store_prices_row.promo_equalized_price_amt == "null"
    And match store_prices_row.promo_equalized_price_denomination == "null"
    And match store_prices_row.promo_equalized_price_unit == "null"
    And match store_prices_row.promo_equivalized_unit_price == "null"
    And match store_prices_row.promo_expiration_ts == "null"
    And match store_prices_row.promo_nfor_cnt == "null"
    And match store_prices_row.promo_price_amt == "null"
    And match store_prices_row.promo_quantity_limit_vlu == "null"
    And match store_prices_row.promo_secondary_description == "null"
    And match store_prices_row.quantity_required_flg == "N"
    * def actual_real_time_price_adjustment_effective_ts = parser.parseDate(store_prices_row.real_time_price_adjustment_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_real_time_price_adjustment_effective_ts == "9999-12-31"
    And match store_prices_row.real_time_price_adjustment_expiration_ts == "null"
    And match store_prices_row.recall_flg == "null"
    And match store_prices_row.reduced_price_amt == 0
    And match store_prices_row.reduced_qty_cnt == 0
    And match store_prices_row.reference_price_amt == "null"
    And match store_prices_row.regular_default_description == "null"
    * def actual_regular_effective_ts = parser.parseDate(store_prices_row.regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_regular_effective_ts == effective_date
    And match store_prices_row.regular_equalized_price_amt == "null"
    And match store_prices_row.regular_equalized_price_denomination == "null"
    And match store_prices_row.regular_equalized_price_unit == "null"
    And match store_prices_row.regular_equivalized_unit_price == "null"
    And match store_prices_row.regular_expiration_ts == "null"
    And match store_prices_row.regular_nfor_cnt == 1
    And match store_prices_row.regular_price_amt == 22.95
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == "00"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == "merchandising-price"
    And match store_prices_row.tare_weight_cd == "0"
    And match store_prices_row.unit_factor_amt == 0
    And match store_prices_row.unit_of_measure == "null"
    And match store_prices_row.unit_per_cd == "null"
    And match store_prices_row.unit_size_cd == "null"
    And match store_prices_row.reference_nfor_cnt == 5
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == "N"

    #Fetch message from Output topic
    #Validate of the json message

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})

    #Validate no records found in store_prices
    * def delete_store_prices_list = cassandra_utility.query(cassandra_session, "select count(*) from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def delete_store_prices_row = get[0] delete_store_prices_list[0:]
    And match delete_store_prices_row.count == 0

    Examples:
      | api-event-call                        | type-of-event                   | fsa_flg |
      | upsert-price-info.feature             | STORE_PRICE_UPDATE_EVENT        | N       |
      | upsert-ace-immediate-event.feature    | STORE_PRICE_ACE_IMMEDIATE_EVENT | N       |
      | upsert-full-load-event.feature        | STORE_PRICE_FULL_LOAD_EVENT     | null    |

  @smoke @regression
  Scenario Outline: upsert_price_info event flow for item linked to percent off promo
    #Read and mock the test payload
    * def upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info_regular_retail_only.json')
    * set upsert_price_info_payload.effDate = "09/18/2024"
    * set upsert_price_info_payload.upc = "0002572545882"
    * set upsert_price_info_payload.loyaltyFlag = 'L'
    * set upsert_price_info_payload.labelCode = 'PFS1'
    * set upsert_price_info_payload.regularPrice = '22.95'
    * set upsert_price_info_payload.promoPrice = '24.49'
    * set upsert_price_info_payload.promoEffectiveDate = "01/24/2024"
    * set upsert_price_info_payload.promoExpirationDate = "10/16/2024"
    * set upsert_price_info_payload.maxCpnQty = 99
    * set upsert_price_info_payload.cpnNo = '0010000000001'
    * set upsert_price_info_payload.promoNFor = 1
    * set upsert_price_info_payload.untFtrAm = 0
    * set upsert_price_info_payload.untPrcSizeCd = null
    * set upsert_price_info_payload.untOvdCd = null
    * set upsert_price_info_payload.easCd = null
    * set upsert_price_info_payload.referenceNFor = 1

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def upc = upsert_price_info_payload.upc
    * def linked_offer_cd = upsert_price_info_payload.cpnNo
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_minus_day = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", -1)
    * def effective_date_plus_day = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", 1)
    * def promo_effective_date = parser.parseDate(upsert_price_info_payload.promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def expiration_date = parser.parseDate(upsert_price_info_payload.promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})
    * def local_price_coupons_epc_lkp_rs = cassandra_utility.executeQuery(cassandra_session, "delete from one_ppc_local_price_coupons_epc_lkp where facility_id = '" + facility_id + "' and item_id = '" + upc + "';")
    * def local_price_coupons_epc_lkp_rs = cassandra_utility.executeQuery(cassandra_session, "delete from one_ppc_local_price_linked_offer_details_lkp where division_id = '" + division + "' and linked_offer_cd = '" + linked_offer_cd + "';")

    #Produce upsert_price_info in desp
    * karate.call('<api-event-call>', upsert_price_info_payload)

    #Validate store_prices record in table
    * def store_prices_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def store_prices_row = get[0] store_prices_list[?(@.effective_date == '2024-09-18T00:00:00Z')]
    Then match store_prices_row.item_id == upc
    * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match store_prices_row.average_weight_per_unit_vlu == "null"
    And match store_prices_row.buy_qty == "null"
    And match store_prices_row.calculated_promo_unit_price_amt == "null"
    And match store_prices_row.calculated_regular_unit_price_amt == "null"
    And match store_prices_row.cents_off_amt == 0
    And match store_prices_row.coupon_type_cd == ""
    And match store_prices_row.default_promo_desc == "null"
    And match store_prices_row.display_template_txt == "YellowTag"
    And match store_prices_row.e_vic_flag == "null"
    And match store_prices_row.electronic_article_surveillance_cd == "null"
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
    And match store_prices_row.event_type_cd == "<type-of-event>"
    And match store_prices_row.fee_links_cd == "0000"
    And match store_prices_row.fsa_flg == "<fsa_flg>"
    And match store_prices_row.get_qty == "null"
    And match store_prices_row.health_saving_account_flg == "null"
    And match store_prices_row.label_cd == "PFS1"
    And match store_prices_row.linked_offer_cd == linked_offer_cd
    And match store_prices_row.loyalty_flg == "L"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.pct_off_vlu == 0
    And match store_prices_row.price_required_flg == "N"
    And match store_prices_row.promo_default_description == "null"
    * def actual_promo_effective_ts = parser.parseDate(store_prices_row.promo_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_promo_effective_ts == "2024-01-24"
    And match store_prices_row.promo_equalized_price_amt == "null"
    And match store_prices_row.promo_equalized_price_denomination == "null"
    And match store_prices_row.promo_equalized_price_unit == "null"
    And match store_prices_row.promo_equivalized_unit_price == "null"
    * def actual_promo_expiration_ts = parser.parseDate(store_prices_row.promo_expiration_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_promo_expiration_ts == expiration_date
    And match store_prices_row.promo_nfor_cnt == 1
    And match store_prices_row.promo_price_amt == 24.49
    And match store_prices_row.promo_quantity_limit_vlu == 99
    And match store_prices_row.promo_secondary_description == "null"
    And match store_prices_row.quantity_required_flg == "N"
    * def actual_real_time_price_adjustment_effective_ts = parser.parseDate(store_prices_row.real_time_price_adjustment_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_real_time_price_adjustment_effective_ts == "9999-12-31"
    And match store_prices_row.real_time_price_adjustment_expiration_ts == "null"
    And match store_prices_row.recall_flg == "null"
    And match store_prices_row.reduced_price_amt == 0
    And match store_prices_row.reduced_qty_cnt == 0
    And match store_prices_row.reference_price_amt == "null"
    And match store_prices_row.regular_default_description == "null"
    * def actual_regular_effective_ts = parser.parseDate(store_prices_row.regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_regular_effective_ts == effective_date
    And match store_prices_row.regular_equalized_price_amt == "null"
    And match store_prices_row.regular_equalized_price_denomination == "null"
    And match store_prices_row.regular_equalized_price_unit == "null"
    And match store_prices_row.regular_equivalized_unit_price == "null"
    And match store_prices_row.regular_expiration_ts == "null"
    And match store_prices_row.regular_nfor_cnt == 1
    And match store_prices_row.regular_price_amt == 22.95
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == "00"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == "merchandising-price"
    And match store_prices_row.tare_weight_cd == "0"
    And match store_prices_row.unit_factor_amt == 0.0
    And match store_prices_row.unit_of_measure == "EA"
    And match store_prices_row.unit_per_cd == "null"
    And match store_prices_row.unit_size_cd == "null"
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == "N"

    #Fetch message from Output topic
    #Validate of the json message

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})
    * def local_price_coupons_epc_lkp_rs = cassandra_utility.executeQuery(cassandra_session, "delete from one_ppc_local_price_coupons_epc_lkp where facility_id = '" + facility_id + "' and item_id = '" + upc + "';")
    * def local_price_coupons_epc_lkp_rs = cassandra_utility.executeQuery(cassandra_session, "delete from one_ppc_local_price_linked_offer_details_lkp where division_id = '" + division + "' and linked_offer_cd = '" + linked_offer_cd + "';")

    Examples:
      | api-event-call                        | type-of-event                   | fsa_flg |
      | upsert-price-info.feature             | STORE_PRICE_UPDATE_EVENT        | N       |
      | upsert-ace-immediate-event.feature    | STORE_PRICE_ACE_IMMEDIATE_EVENT | N       |
      | upsert-full-load-event.feature        | STORE_PRICE_FULL_LOAD_EVENT     | null    |

  @smoke @regression
  Scenario: upsert_price_info event flow for item linked to BOGO promo and loyalty flag B
    #Read and mock the test payload
    * def upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info_regular_retail_only.json')
    * set upsert_price_info_payload.upc = "0007570615100"
    * set upsert_price_info_payload.effDate = "08/07/2024"
    * set upsert_price_info_payload.loyaltyFlag = 'B'
    * set upsert_price_info_payload.labelCode = 'CLBO'
    * set upsert_price_info_payload.regularPrice = '8.99'
    * set upsert_price_info_payload.promoPrice = '8.99'
    * set upsert_price_info_payload.promoEffectiveDate = "08/07/2024"
    * set upsert_price_info_payload.promoExpirationDate = "08/14/2030"
    * set upsert_price_info_payload.maxCpnQty = 99
    * set upsert_price_info_payload.cpnNo = '0010000000002'
    * set upsert_price_info_payload.promoNFor = 2
    * set upsert_price_info_payload.untFtrAm = 20.8
    * set upsert_price_info_payload.untPrcSizeCd = "A"
    * set upsert_price_info_payload.untOvdCd = "A"
    * set upsert_price_info_payload.easCd = null

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def upc = upsert_price_info_payload.upc
    * def linked_offer_cd = upsert_price_info_payload.cpnNo
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_minus_day = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", -1)
    * def effective_date_plus_day = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", 1)
    * def promo_effective_date = parser.parseDate(upsert_price_info_payload.promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def expiration_date = parser.parseDate(upsert_price_info_payload.promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})
    * def local_price_coupons_epc_lkp_rs = cassandra_utility.executeQuery(cassandra_session, "delete from one_ppc_local_price_coupons_epc_lkp where facility_id = '" + facility_id + "' and item_id = '" + upc + "';")
    * def local_price_coupons_epc_lkp_rs = cassandra_utility.executeQuery(cassandra_session, "delete from one_ppc_local_price_linked_offer_details_lkp where division_id = '" + division + "' and linked_offer_cd = '" + linked_offer_cd + "';")

    #Produce upsert_price_info in desp
    * karate.call('upsert-price-info.feature', upsert_price_info_payload)

    #Validate store_prices record in table
    * def store_prices_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def store_prices_row = get[0] store_prices_list[?(@.effective_date == '2024-08-07T00:00:00Z')]
    Then match store_prices_row.item_id == upc
    * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match store_prices_row.average_weight_per_unit_vlu == "null"
    And match store_prices_row.buy_qty == "null"
    And match store_prices_row.calculated_promo_unit_price_amt == "null"
    And match store_prices_row.calculated_regular_unit_price_amt == "null"
    And match store_prices_row.cents_off_amt == 0.00
    And match store_prices_row.coupon_type_cd == ""
    And match store_prices_row.default_promo_desc == "null"
    And match store_prices_row.display_template_txt == "BOGO-1"
    And match store_prices_row.e_vic_flag == "null"
    And match store_prices_row.electronic_article_surveillance_cd == "null"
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
    And match store_prices_row.fee_links_cd == "0000"
    And match store_prices_row.fsa_flg == "N"
    And match store_prices_row.get_qty == "null"
    And match store_prices_row.health_saving_account_flg == "null"
    And match store_prices_row.label_cd == "CLBO"
    And match store_prices_row.linked_offer_cd == linked_offer_cd
    And match store_prices_row.loyalty_flg == "B"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.pct_off_vlu == 0
    And match store_prices_row.price_required_flg == "N"
    And match store_prices_row.promo_default_description == "null"
    * def actual_promo_effective_ts = parser.parseDate(store_prices_row.promo_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_promo_effective_ts == effective_date
    And match store_prices_row.promo_equalized_price_amt == 21.61
    And match store_prices_row.promo_equalized_price_denomination == "CENT"
    And match store_prices_row.promo_equalized_price_unit == "PER OUNCE"
    And match store_prices_row.promo_equivalized_unit_price == "null"
    * def actual_promo_expiration_ts = parser.parseDate(store_prices_row.promo_expiration_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_promo_expiration_ts == expiration_date
    And match store_prices_row.promo_nfor_cnt == 2
    And match store_prices_row.promo_price_amt == 8.99
    And match store_prices_row.promo_quantity_limit_vlu == 99
    And match store_prices_row.promo_secondary_description == "null"
    And match store_prices_row.quantity_required_flg == "N"
    * def actual_real_time_price_adjustment_effective_ts = parser.parseDate(store_prices_row.real_time_price_adjustment_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_real_time_price_adjustment_effective_ts == "9999-12-31"
    And match store_prices_row.real_time_price_adjustment_expiration_ts == "null"
    And match store_prices_row.recall_flg == "null"
    And match store_prices_row.reduced_price_amt == 0
    And match store_prices_row.reduced_qty_cnt == 0
    And match store_prices_row.reference_price_amt == "null"
    And match store_prices_row.regular_default_description == "null"
    * def actual_regular_effective_ts = parser.parseDate(store_prices_row.regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_regular_effective_ts == effective_date
    And match store_prices_row.regular_equalized_price_amt == 43.22
    And match store_prices_row.regular_equalized_price_denomination == "CENT"
    And match store_prices_row.regular_equalized_price_unit == "PER OUNCE"
    And match store_prices_row.regular_equivalized_unit_price == "null"
    And match store_prices_row.regular_expiration_ts == "null"
    And match store_prices_row.regular_nfor_cnt == 1
    And match store_prices_row.regular_price_amt == 8.99
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == "00"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == "merchandising-price"
    And match store_prices_row.tare_weight_cd == "0"
    And match store_prices_row.unit_factor_amt == 20.8
    And match store_prices_row.unit_of_measure == "OZ"
    And match store_prices_row.unit_per_cd == "A"
    And match store_prices_row.unit_size_cd == "A"
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == "N"

    #Fetch message from Output topic
    #Validate of the json message

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})
    * def local_price_coupons_epc_lkp_rs = cassandra_utility.executeQuery(cassandra_session, "delete from one_ppc_local_price_coupons_epc_lkp where facility_id = '" + facility_id + "' and item_id = '" + upc + "';")
    * def local_price_coupons_epc_lkp_rs = cassandra_utility.executeQuery(cassandra_session, "delete from one_ppc_local_price_linked_offer_details_lkp where division_id = '" + division + "' and linked_offer_cd = '" + linked_offer_cd + "';")

  @smoke @regression
  Scenario: upsert_price_info event flow for item linked to Cents promo and loyalty flag L
    #Read and mock the test payload
    * def upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info_regular_retail_only.json')
    * set upsert_price_info_payload.upc = "0004126000324"
    * set upsert_price_info_payload.effDate = "08/26/2024"
    * set upsert_price_info_payload.loyaltyFlag = 'L'
    * set upsert_price_info_payload.labelCode = 'PFS1'
    * set upsert_price_info_payload.regularPrice = '3.79'
    * set upsert_price_info_payload.promoPrice = '3.29'
    * set upsert_price_info_payload.promoNFor = 1
    * set upsert_price_info_payload.promoEffectiveDate = "08/10/2024"
    * set upsert_price_info_payload.promoExpirationDate = "09/04/2030"
    * set upsert_price_info_payload.maxCpnQty = 99
    * set upsert_price_info_payload.cpnNo = '0010000000003'
    * set upsert_price_info_payload.untFtrAm = 1
    * set upsert_price_info_payload.untPrcSizeCd = "D"
    * set upsert_price_info_payload.untOvdCd = "D"
    * set upsert_price_info_payload.easCd = null

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def upc = upsert_price_info_payload.upc
    * def linked_offer_cd = upsert_price_info_payload.cpnNo
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_minus_day = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", -1)
    * def effective_date_plus_day = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", 1)
    * def promo_effective_date = parser.parseDate(upsert_price_info_payload.promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def expiration_date = parser.parseDate(upsert_price_info_payload.promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})
    * def local_price_coupons_epc_lkp_rs = cassandra_utility.executeQuery(cassandra_session, "delete from one_ppc_local_price_coupons_epc_lkp where facility_id = '" + facility_id + "' and item_id = '" + upc + "';")
    * def local_price_coupons_epc_lkp_rs = cassandra_utility.executeQuery(cassandra_session, "delete from one_ppc_local_price_linked_offer_details_lkp where division_id = '" + division + "' and linked_offer_cd = '" + linked_offer_cd + "';")

    #Produce upsert_price_info in desp
    * karate.call('upsert-price-info.feature', upsert_price_info_payload)

    #Validate store_prices record in table
    * def store_prices_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def store_prices_row = get[0] store_prices_list[?(@.effective_date == '2024-08-26T00:00:00Z')]
    Then match store_prices_row.item_id == upc
    * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match store_prices_row.average_weight_per_unit_vlu == "null"
    And match store_prices_row.buy_qty == "null"
    And match store_prices_row.calculated_promo_unit_price_amt == "null"
    And match store_prices_row.calculated_regular_unit_price_amt == "null"
    And match store_prices_row.cents_off_amt == 0
    And match store_prices_row.coupon_type_cd == ""
    And match store_prices_row.default_promo_desc == "null"
    And match store_prices_row.display_template_txt == "YellowTag"
    And match store_prices_row.e_vic_flag == "null"
    And match store_prices_row.electronic_article_surveillance_cd == "null"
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
    And match store_prices_row.fee_links_cd == "0000"
    And match store_prices_row.fsa_flg == "N"
    And match store_prices_row.get_qty == "null"
    And match store_prices_row.health_saving_account_flg == "null"
    And match store_prices_row.label_cd == "PFS1"
    And match store_prices_row.linked_offer_cd == linked_offer_cd
    And match store_prices_row.loyalty_flg == "L"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.pct_off_vlu == 0.0
    And match store_prices_row.price_required_flg == "N"
    And match store_prices_row.promo_default_description == "null"
    * def actual_promo_effective_ts = parser.parseDate(store_prices_row.promo_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_promo_effective_ts == promo_effective_date
    And match store_prices_row.promo_equalized_price_amt == 3.29
    And match store_prices_row.promo_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.promo_equalized_price_unit == "PER EACH"
    And match store_prices_row.promo_equivalized_unit_price == "null"
    * def actual_promo_expiration_ts = parser.parseDate(store_prices_row.promo_expiration_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_promo_expiration_ts == expiration_date
    And match store_prices_row.promo_nfor_cnt == 1
    And match store_prices_row.promo_price_amt == 3.29
    And match store_prices_row.promo_quantity_limit_vlu == 99
    And match store_prices_row.promo_secondary_description == "null"
    And match store_prices_row.quantity_required_flg == "N"
    * def actual_real_time_price_adjustment_effective_ts = parser.parseDate(store_prices_row.real_time_price_adjustment_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_real_time_price_adjustment_effective_ts == "9999-12-31"
    And match store_prices_row.real_time_price_adjustment_expiration_ts == "null"
    And match store_prices_row.recall_flg == "null"
    And match store_prices_row.reduced_price_amt == 0
    And match store_prices_row.reduced_qty_cnt == 0
    And match store_prices_row.reference_price_amt == "null"
    And match store_prices_row.regular_default_description == "null"
    * def actual_regular_effective_ts = parser.parseDate(store_prices_row.regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_regular_effective_ts == effective_date
    And match store_prices_row.regular_equalized_price_amt == 3.79
    And match store_prices_row.regular_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.regular_equivalized_unit_price == "null"
    And match store_prices_row.regular_expiration_ts == "null"
    And match store_prices_row.regular_nfor_cnt == 1
    And match store_prices_row.regular_price_amt == 3.79
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == "00"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == "merchandising-price"
    And match store_prices_row.tare_weight_cd == '0'
    And match store_prices_row.unit_factor_amt == 1.0
    And match store_prices_row.unit_of_measure == "EA"
    And match store_prices_row.unit_per_cd == "D"
    And match store_prices_row.unit_size_cd == "D"
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == "N"

    #Fetch message from Output topic
    #Validate of the json message

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})
    * def local_price_coupons_epc_lkp_rs = cassandra_utility.executeQuery(cassandra_session, "delete from one_ppc_local_price_coupons_epc_lkp where facility_id = '" + facility_id + "' and item_id = '" + upc + "';")
    * def local_price_coupons_epc_lkp_rs = cassandra_utility.executeQuery(cassandra_session, "delete from one_ppc_local_price_linked_offer_details_lkp where division_id = '" + division + "' and linked_offer_cd = '" + linked_offer_cd + "';")

  @smoke @regression
  Scenario: upsert_price_info event flow for item linked to BOGO promo and loyalty flag L
    #Read and mock the test payload
    * def upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info_regular_retail_only.json')
    * set upsert_price_info_payload.upc = "0003400029005"
    * set upsert_price_info_payload.effDate = "08/12/2024"
    * set upsert_price_info_payload.loyaltyFlag = 'L'
    * set upsert_price_info_payload.labelCode = 'PFS1'
    * set upsert_price_info_payload.regularPrice = '6.99'
    * set upsert_price_info_payload.promoPrice = '13.98'
    * set upsert_price_info_payload.promoNFor = 3
    * set upsert_price_info_payload.promoEffectiveDate = "08/07/2024"
    * set upsert_price_info_payload.promoExpirationDate = "08/14/2030"
    * set upsert_price_info_payload.maxCpnQty = 99
    * set upsert_price_info_payload.cpnNo = '0010000000004'
    * set upsert_price_info_payload.untFtrAm = 9.3
    * set upsert_price_info_payload.untPrcSizeCd = "A"
    * set upsert_price_info_payload.untOvdCd = "A"
    * set upsert_price_info_payload.easCd = null

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def upc = upsert_price_info_payload.upc
    * def linked_offer_cd = upsert_price_info_payload.cpnNo
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_minus_day = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", -1)
    * def effective_date_plus_day = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", 1)
    * def promo_effective_date = parser.parseDate(upsert_price_info_payload.promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def expiration_date = parser.parseDate(upsert_price_info_payload.promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})
    * def local_price_coupons_epc_lkp_rs = cassandra_utility.executeQuery(cassandra_session, "delete from one_ppc_local_price_coupons_epc_lkp where facility_id = '" + facility_id + "' and item_id = '" + upc + "';")
    * def local_price_coupons_epc_lkp_rs = cassandra_utility.executeQuery(cassandra_session, "delete from one_ppc_local_price_linked_offer_details_lkp where division_id = '" + division + "' and linked_offer_cd = '" + linked_offer_cd + "';")

    #Produce upsert_price_info in desp
    * karate.call('upsert-price-info.feature', upsert_price_info_payload)

    #Validate store_prices record in table
    * def store_prices_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def store_prices_row = get[0] store_prices_list[?(@.effective_date == '2024-08-12T00:00:00Z')]
    Then match store_prices_row.item_id == upc
    * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match store_prices_row.average_weight_per_unit_vlu == "null"
    And match store_prices_row.buy_qty == "null"
    And match store_prices_row.calculated_promo_unit_price_amt == "null"
    And match store_prices_row.calculated_regular_unit_price_amt == "null"
    And match store_prices_row.cents_off_amt == 0
    And match store_prices_row.coupon_type_cd == ""
    And match store_prices_row.default_promo_desc == "null"
    And match store_prices_row.display_template_txt == "YellowTag"
    And match store_prices_row.e_vic_flag == "null"
    And match store_prices_row.electronic_article_surveillance_cd == "null"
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
    And match store_prices_row.fee_links_cd == "0000"
    And match store_prices_row.fsa_flg == "N"
    And match store_prices_row.get_qty == "null"
    And match store_prices_row.health_saving_account_flg == "null"
    And match store_prices_row.label_cd == "PFS1"
    And match store_prices_row.linked_offer_cd == linked_offer_cd
    And match store_prices_row.loyalty_flg == "L"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.pct_off_vlu == 0
    And match store_prices_row.price_required_flg == "N"
    And match store_prices_row.promo_default_description == "null"
    * def actual_promo_effective_ts = parser.parseDate(store_prices_row.promo_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_promo_effective_ts == promo_effective_date
    And match store_prices_row.promo_equalized_price_amt == 50.11
    And match store_prices_row.promo_equalized_price_denomination == "CENT"
    And match store_prices_row.promo_equalized_price_unit == "PER OUNCE"
    And match store_prices_row.promo_equivalized_unit_price == "null"
    * def actual_promo_expiration_ts = parser.parseDate(store_prices_row.promo_expiration_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_promo_expiration_ts == expiration_date
    And match store_prices_row.promo_nfor_cnt == 3
    And match store_prices_row.promo_price_amt == 13.98
    And match store_prices_row.promo_quantity_limit_vlu == 99
    And match store_prices_row.promo_secondary_description == "null"
    And match store_prices_row.quantity_required_flg == "N"
    * def actual_real_time_price_adjustment_effective_ts = parser.parseDate(store_prices_row.real_time_price_adjustment_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_real_time_price_adjustment_effective_ts == "9999-12-31"
    And match store_prices_row.real_time_price_adjustment_expiration_ts == "null"
    And match store_prices_row.recall_flg == "null"
    And match store_prices_row.reduced_price_amt == 0.00
    And match store_prices_row.reduced_qty_cnt == 0
    And match store_prices_row.reference_price_amt == "null"
    And match store_prices_row.regular_default_description == "null"
    * def actual_regular_effective_ts = parser.parseDate(store_prices_row.regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_regular_effective_ts == effective_date
    And match store_prices_row.regular_equalized_price_amt == 75.16
    And match store_prices_row.regular_equalized_price_denomination == "CENT"
    And match store_prices_row.regular_equalized_price_unit == "PER OUNCE"
    And match store_prices_row.regular_equivalized_unit_price == "null"
    And match store_prices_row.regular_expiration_ts == "null"
    And match store_prices_row.regular_nfor_cnt == 1
    And match store_prices_row.regular_price_amt == 6.99
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == "00"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == "merchandising-price"
    And match store_prices_row.tare_weight_cd == '0'
    And match store_prices_row.unit_factor_amt == 9.3
    And match store_prices_row.unit_of_measure == "OZ"
    And match store_prices_row.unit_per_cd == "A"
    And match store_prices_row.unit_size_cd == "A"
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == "N"

    #Fetch message from Output topic
    #Validate of the json message

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})
    * def local_price_coupons_epc_lkp_rs = cassandra_utility.executeQuery(cassandra_session, "delete from one_ppc_local_price_coupons_epc_lkp where facility_id = '" + facility_id + "' and item_id = '" + upc + "';")
    * def local_price_coupons_epc_lkp_rs = cassandra_utility.executeQuery(cassandra_session, "delete from one_ppc_local_price_linked_offer_details_lkp where division_id = '" + division + "' and linked_offer_cd = '" + linked_offer_cd + "';")

  @smoke @regression
  Scenario: upsert_price_info event flow for item linked to MUST BUY promo
    #Read and mock the test payload
    * def upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info_regular_retail_only.json')
    * set upsert_price_info_payload.upc = "0007800001640"
    * set upsert_price_info_payload.effDate = "08/21/2024"
    * set upsert_price_info_payload.loyaltyFlag = 'L'
    * set upsert_price_info_payload.labelCode = 'WQTY'
    * set upsert_price_info_payload.regularPrice = '2.49'
    * set upsert_price_info_payload.promoPrice = '4.0'
    * set upsert_price_info_payload.promoNFor = 2
    * set upsert_price_info_payload.promoEffectiveDate = "06/26/2024"
    * set upsert_price_info_payload.promoExpirationDate = "02/05/2030"
    * set upsert_price_info_payload.maxCpnQty = 99
    * set upsert_price_info_payload.cpnNo = '0010000000005'
    * set upsert_price_info_payload.untFtrAm = 20
    * set upsert_price_info_payload.untPrcSizeCd = "W"
    * set upsert_price_info_payload.untOvdCd = "W"
    * set upsert_price_info_payload.easCd = null
    * set upsert_price_info_payload.depPluNo = '9740'

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def upc = upsert_price_info_payload.upc
    * def linked_offer_cd = upsert_price_info_payload.cpnNo
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_minus_day = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", -1)
    * def effective_date_plus_day = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", 1)
    * def promo_effective_date = parser.parseDate(upsert_price_info_payload.promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def expiration_date = parser.parseDate(upsert_price_info_payload.promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})
    * def local_price_coupons_epc_lkp_rs = cassandra_utility.executeQuery(cassandra_session, "delete from one_ppc_local_price_coupons_epc_lkp where facility_id = '" + facility_id + "' and item_id = '" + upc + "';")
    * def local_price_coupons_epc_lkp_rs = cassandra_utility.executeQuery(cassandra_session, "delete from one_ppc_local_price_linked_offer_details_lkp where division_id = '" + division + "' and linked_offer_cd = '" + linked_offer_cd + "';")

    #Produce upsert_price_info in desp
    * karate.call('upsert-price-info.feature', upsert_price_info_payload)

    #Validate store_prices record in table
    * def store_prices_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def store_prices_row = get[0] store_prices_list[?(@.effective_date == '2024-08-21T00:00:00Z')]
    Then match store_prices_row.item_id == upc
    * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match store_prices_row.average_weight_per_unit_vlu == "null"
    And match store_prices_row.buy_qty == "null"
    And match store_prices_row.calculated_promo_unit_price_amt == "null"
    And match store_prices_row.calculated_regular_unit_price_amt == "null"
    And match store_prices_row.cents_off_amt == 0.00
    And match store_prices_row.coupon_type_cd == ""
    And match store_prices_row.default_promo_desc == "null"
    And match store_prices_row.display_template_txt == "MustBuy"
    And match store_prices_row.e_vic_flag == "null"
    And match store_prices_row.electronic_article_surveillance_cd == "null"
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
    And match store_prices_row.fee_links_cd == "9740"
    And match store_prices_row.fsa_flg == "N"
    And match store_prices_row.get_qty == "null"
    And match store_prices_row.health_saving_account_flg == "null"
    And match store_prices_row.label_cd == "WQTY"
    And match store_prices_row.linked_offer_cd == linked_offer_cd
    And match store_prices_row.loyalty_flg == "L"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.pct_off_vlu == 0.0
    And match store_prices_row.price_required_flg == "N"
    And match store_prices_row.promo_default_description == "null"
    * def actual_promo_effective_ts = parser.parseDate(store_prices_row.promo_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_promo_effective_ts == promo_effective_date
    And match store_prices_row.promo_equalized_price_amt == 10.00
    And match store_prices_row.promo_equalized_price_denomination == "CENT"
    And match store_prices_row.promo_equalized_price_unit == "PER FLUID OUNCE"
    And match store_prices_row.promo_equivalized_unit_price == "null"
    * def actual_promo_expiration_ts = parser.parseDate(store_prices_row.promo_expiration_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_promo_expiration_ts == expiration_date
    And match store_prices_row.promo_nfor_cnt == 2
    And match store_prices_row.promo_price_amt == 4.0
    And match store_prices_row.promo_quantity_limit_vlu == 99
    And match store_prices_row.promo_secondary_description == "null"
    And match store_prices_row.quantity_required_flg == "N"
    * def actual_real_time_price_adjustment_effective_ts = parser.parseDate(store_prices_row.real_time_price_adjustment_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_real_time_price_adjustment_effective_ts == "9999-12-31"
    And match store_prices_row.real_time_price_adjustment_expiration_ts == "null"
    And match store_prices_row.recall_flg == "null"
    And match store_prices_row.reduced_price_amt == 0
    And match store_prices_row.reduced_qty_cnt ==0
    And match store_prices_row.reference_price_amt == "null"
    And match store_prices_row.regular_default_description == "null"
    * def actual_regular_effective_ts = parser.parseDate(store_prices_row.regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_regular_effective_ts == effective_date
    And match store_prices_row.regular_equalized_price_amt == 12.45
    And match store_prices_row.regular_equalized_price_denomination == "CENT"
    And match store_prices_row.regular_equalized_price_unit == "PER FLUID OUNCE"
    And match store_prices_row.regular_equivalized_unit_price == "null"
    And match store_prices_row.regular_expiration_ts == "null"
    And match store_prices_row.regular_nfor_cnt == 1
    And match store_prices_row.regular_price_amt == 2.49
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == "00"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == "merchandising-price"
    And match store_prices_row.tare_weight_cd == '0'
    And match store_prices_row.unit_factor_amt == 20.0
    And match store_prices_row.unit_of_measure == "FO"
    And match store_prices_row.unit_per_cd == "W"
    And match store_prices_row.unit_size_cd == "W"
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == "N"

    #Fetch message from Output topic
    #Validate of the json message

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})
    * def local_price_coupons_epc_lkp_rs = cassandra_utility.executeQuery(cassandra_session, "delete from one_ppc_local_price_coupons_epc_lkp where facility_id = '" + facility_id + "' and item_id = '" + upc + "';")
    * def local_price_coupons_epc_lkp_rs = cassandra_utility.executeQuery(cassandra_session, "delete from one_ppc_local_price_linked_offer_details_lkp where division_id = '" + division + "' and linked_offer_cd = '" + linked_offer_cd + "';")

  @smoke @regression
  Scenario Outline: Validate that the Azure POSH consumer overwrites record when a request is sent for the same item and effective date
    #Read and mock the test payload
    * def upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info_regular_retail_only.json')
    * set upsert_price_info_payload.upc = "0073468949241"
    * set upsert_price_info_payload.effDate = "08/31/2024"
    * set upsert_price_info_payload.loyaltyFlag = 'L'
    * set upsert_price_info_payload.labelCode = 'PFS1'
    * set upsert_price_info_payload.regularPrice = '24.99'
    * set upsert_price_info_payload.promoPrice = '12.49'
    * set upsert_price_info_payload.promoNFor = 1
    * set upsert_price_info_payload.promoEffectiveDate = "08/31/2024"
    * set upsert_price_info_payload.promoExpirationDate = "09/12/2024"
    * set upsert_price_info_payload.maxCpnQty = 99
    * set upsert_price_info_payload.cpnNo = '0010000011689'
    * set upsert_price_info_payload.untFtrAm = 1
    * set upsert_price_info_payload.untPrcSizeCd = "D"
    * set upsert_price_info_payload.untOvdCd = "D"
    * set upsert_price_info_payload.easCd = null

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def upc = upsert_price_info_payload.upc
    * def linked_offer_cd = upsert_price_info_payload.cpnNo
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_minus_day = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", -1)
    * def effective_date_plus_day = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", 1)
    * def promo_effective_date = parser.parseDate(upsert_price_info_payload.promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def expiration_date = parser.parseDate(upsert_price_info_payload.promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})
    * def local_price_coupons_epc_lkp_rs = cassandra_utility.executeQuery(cassandra_session, "delete from one_ppc_local_price_coupons_epc_lkp where facility_id = '" + facility_id + "' and item_id = '" + upc + "';")
    * def local_price_coupons_epc_lkp_rs = cassandra_utility.executeQuery(cassandra_session, "delete from one_ppc_local_price_linked_offer_details_lkp where division_id = '" + division + "' and linked_offer_cd = '" + linked_offer_cd + "';")

    #Produce upsert_price_info in desp
    * karate.call('<api-event-call>', upsert_price_info_payload)

    #Validate store_prices record in table
    * def store_prices_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def store_prices_row = get[0] store_prices_list[?(@.effective_date == '2024-08-31T00:00:00Z')]
    Then match store_prices_row.item_id == upc
    * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match store_prices_row.average_weight_per_unit_vlu == "null"
    And match store_prices_row.buy_qty == "null"
    And match store_prices_row.calculated_promo_unit_price_amt == "null"
    And match store_prices_row.calculated_regular_unit_price_amt == "null"
    And match store_prices_row.cents_off_amt == 0.00
    And match store_prices_row.coupon_type_cd == ""
    And match store_prices_row.default_promo_desc == "null"
    And match store_prices_row.display_template_txt == "YellowTag"
    And match store_prices_row.e_vic_flag == "null"
    And match store_prices_row.electronic_article_surveillance_cd == "null"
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
    And match store_prices_row.event_type_cd == "<type-of-event>"
    And match store_prices_row.fee_links_cd == "0000"
    And match store_prices_row.fsa_flg == "<fsa_flg>"
    And match store_prices_row.get_qty == "null"
    And match store_prices_row.health_saving_account_flg == "null"
    And match store_prices_row.label_cd == "PFS1"
    And match store_prices_row.linked_offer_cd == linked_offer_cd
    And match store_prices_row.loyalty_flg == "L"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.pct_off_vlu == 0.0
    And match store_prices_row.price_required_flg == "N"
    And match store_prices_row.promo_default_description == "null"
    * def actual_promo_effective_ts = parser.parseDate(store_prices_row.promo_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_promo_effective_ts == promo_effective_date
    And match store_prices_row.promo_equalized_price_amt == 12.49
    And match store_prices_row.promo_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.promo_equalized_price_unit == "PER EACH"
    And match store_prices_row.promo_equivalized_unit_price == "null"
    * def actual_promo_expiration_ts = parser.parseDate(store_prices_row.promo_expiration_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_promo_expiration_ts == expiration_date
    And match store_prices_row.promo_nfor_cnt == 1
    And match store_prices_row.promo_price_amt == 12.49
    And match store_prices_row.promo_quantity_limit_vlu == 99
    And match store_prices_row.promo_secondary_description == "null"
    And match store_prices_row.quantity_required_flg == "N"
    * def actual_real_time_price_adjustment_effective_ts = parser.parseDate(store_prices_row.real_time_price_adjustment_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_real_time_price_adjustment_effective_ts == "9999-12-31"
    And match store_prices_row.real_time_price_adjustment_expiration_ts == "null"
    And match store_prices_row.recall_flg == "null"
    And match store_prices_row.reduced_price_amt == 0
    And match store_prices_row.reduced_qty_cnt ==0
    And match store_prices_row.reference_nfor_cnt ==1
    And match store_prices_row.reference_price_amt == "null"
    And match store_prices_row.regular_default_description == "null"
    * def actual_regular_effective_ts = parser.parseDate(store_prices_row.regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_regular_effective_ts == effective_date
    And match store_prices_row.regular_equalized_price_amt == 24.99
    And match store_prices_row.regular_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.regular_equivalized_unit_price == "null"
    And match store_prices_row.regular_expiration_ts == "null"
    And match store_prices_row.regular_nfor_cnt == 1
    And match store_prices_row.regular_price_amt == 24.99
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == "00"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == "merchandising-price"
    And match store_prices_row.tare_weight_cd == '0'
    And match store_prices_row.unit_factor_amt == 1.0
    And match store_prices_row.unit_of_measure == "null"
    And match store_prices_row.unit_per_cd == "D"
    And match store_prices_row.unit_size_cd == "D"
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == "N"

    #Read and mock the test payload
    * def overwrite_upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info_regular_retail_only.json')
    * set overwrite_upsert_price_info_payload.upc = "0073468949241"
    * set overwrite_upsert_price_info_payload.effDate = "08/31/2024"
    * set overwrite_upsert_price_info_payload.loyaltyFlag = 'L'
    * set overwrite_upsert_price_info_payload.labelCode = 'PFS1'
    * set overwrite_upsert_price_info_payload.regularPrice = '30.99'
    * set overwrite_upsert_price_info_payload.promoPrice = '15.49'
    * set overwrite_upsert_price_info_payload.promoNFor = 1
    * set overwrite_upsert_price_info_payload.promoEffectiveDate = "08/31/2024"
    * set overwrite_upsert_price_info_payload.promoExpirationDate = "09/19/2024"
    * set overwrite_upsert_price_info_payload.maxCpnQty = 99
    * set overwrite_upsert_price_info_payload.cpnNo = '0010000011689'
    * set overwrite_upsert_price_info_payload.untFtrAm = 1
    * set overwrite_upsert_price_info_payload.referenceNFor = null
    * set overwrite_upsert_price_info_payload.untPrcSizeCd = "D"
    * set overwrite_upsert_price_info_payload.untOvdCd = "D"
    * set overwrite_upsert_price_info_payload.easCd = null

    * def overwritten_expiration_date = parser.parseDate(overwrite_upsert_price_info_payload.promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Produce upsert_price_info in desp
    * karate.call('<api-event-call>',  overwrite_upsert_price_info_payload)

    #Validate store_prices record in table
    * def store_prices_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def store_prices_row = get[0] store_prices_list[?(@.effective_date == '2024-08-31T00:00:00Z')]
    Then match store_prices_row.item_id == upc
    * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match store_prices_row.average_weight_per_unit_vlu == "null"
    And match store_prices_row.buy_qty == "null"
    And match store_prices_row.calculated_promo_unit_price_amt == "null"
    And match store_prices_row.calculated_regular_unit_price_amt == "null"
    And match store_prices_row.cents_off_amt == 0.00
    And match store_prices_row.coupon_type_cd == ""
    And match store_prices_row.default_promo_desc == "null"
    And match store_prices_row.display_template_txt == "YellowTag"
    And match store_prices_row.e_vic_flag == "null"
    And match store_prices_row.electronic_article_surveillance_cd == "null"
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
    And match store_prices_row.event_type_cd == "<type-of-event>"
    And match store_prices_row.fee_links_cd == "0000"
    And match store_prices_row.fsa_flg == "<fsa_flg>"
    And match store_prices_row.get_qty == "null"
    And match store_prices_row.health_saving_account_flg == "null"
    And match store_prices_row.label_cd == "PFS1"
    And match store_prices_row.linked_offer_cd == linked_offer_cd
    And match store_prices_row.loyalty_flg == "L"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.pct_off_vlu == 0.0
    And match store_prices_row.price_required_flg == "N"
    And match store_prices_row.promo_default_description == "null"
    * def actual_promo_effective_ts = parser.parseDate(store_prices_row.promo_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_promo_effective_ts == promo_effective_date
    And match store_prices_row.promo_equalized_price_amt == 15.49
    And match store_prices_row.promo_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.promo_equalized_price_unit == "PER EACH"
    And match store_prices_row.promo_equivalized_unit_price == "null"
    * def actual_promo_expiration_ts = parser.parseDate(store_prices_row.promo_expiration_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_promo_expiration_ts == overwritten_expiration_date
    And match store_prices_row.promo_nfor_cnt == 1
    And match store_prices_row.promo_price_amt == 15.49
    And match store_prices_row.promo_quantity_limit_vlu == 99
    And match store_prices_row.promo_secondary_description == "null"
    And match store_prices_row.quantity_required_flg == "N"
    * def actual_real_time_price_adjustment_effective_ts = parser.parseDate(store_prices_row.real_time_price_adjustment_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_real_time_price_adjustment_effective_ts == "9999-12-31"
    And match store_prices_row.real_time_price_adjustment_expiration_ts == "null"
    And match store_prices_row.recall_flg == "null"
    And match store_prices_row.reduced_price_amt == 0
    And match store_prices_row.reduced_qty_cnt ==0
    And match store_prices_row.reference_nfor_cnt =="null"
    And match store_prices_row.reference_price_amt == "null"
    And match store_prices_row.regular_default_description == "null"
    * def actual_regular_effective_ts = parser.parseDate(store_prices_row.regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_regular_effective_ts == effective_date
    And match store_prices_row.regular_equalized_price_amt == 30.99
    And match store_prices_row.regular_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.regular_equivalized_unit_price == "null"
    And match store_prices_row.regular_expiration_ts == "null"
    And match store_prices_row.regular_nfor_cnt == 1
    And match store_prices_row.regular_price_amt == 30.99
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == "00"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == "merchandising-price"
    And match store_prices_row.tare_weight_cd == '0'
    And match store_prices_row.unit_factor_amt == 1.0
    And match store_prices_row.unit_of_measure == "null"
    And match store_prices_row.unit_per_cd == "D"
    And match store_prices_row.unit_size_cd == "D"
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == "N"

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})
    * def local_price_coupons_epc_lkp_rs = cassandra_utility.executeQuery(cassandra_session, "delete from one_ppc_local_price_coupons_epc_lkp where facility_id = '" + facility_id + "' and item_id = '" + upc + "';")
    * def local_price_coupons_epc_lkp_rs = cassandra_utility.executeQuery(cassandra_session, "delete from one_ppc_local_price_linked_offer_details_lkp where division_id = '" + division + "' and linked_offer_cd = '" + linked_offer_cd + "';")

    Examples:
      | api-event-call                        | type-of-event                   | fsa_flg |
      | upsert-price-info.feature             | STORE_PRICE_UPDATE_EVENT        | N       |
      | upsert-ace-immediate-event.feature    | STORE_PRICE_ACE_IMMEDIATE_EVENT | N       |
      | upsert-full-load-event.feature        | STORE_PRICE_FULL_LOAD_EVENT     | null    |

  @smoke @regression
  Scenario Outline: Validate that the Azure POSH consumer DOES NOT overwrite records with requests that are sent for same item but different effective date
    #Read and mock the test payload
    * def upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info_regular_retail_only.json')
    * set upsert_price_info_payload.upc = "0073468949242"
    * set upsert_price_info_payload.effDate = "08/31/2024"
    * set upsert_price_info_payload.loyaltyFlag = 'L'
    * set upsert_price_info_payload.labelCode = 'PFS1'
    * set upsert_price_info_payload.regularPrice = '30.99'
    * set upsert_price_info_payload.promoPrice = '15.49'
    * set upsert_price_info_payload.promoNFor = 1
    * set upsert_price_info_payload.promoEffectiveDate = "08/31/2024"
    * set upsert_price_info_payload.promoExpirationDate = "09/19/2024"
    * set upsert_price_info_payload.maxCpnQty = 99
    * set upsert_price_info_payload.cpnNo = '0010000011689'
    * set upsert_price_info_payload.untFtrAm = 1
    * set upsert_price_info_payload.untPrcSizeCd = "D"
    * set upsert_price_info_payload.untOvdCd = "D"
    * set upsert_price_info_payload.easCd = null

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def upc = upsert_price_info_payload.upc
    * def linked_offer_cd = upsert_price_info_payload.cpnNo
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_minus_day = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", -1)
    * def effective_date_plus_day = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", 1)
    * def promo_effective_date = parser.parseDate(upsert_price_info_payload.promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def expiration_date = parser.parseDate(upsert_price_info_payload.promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})
    * def local_price_coupons_epc_lkp_rs = cassandra_utility.executeQuery(cassandra_session, "delete from one_ppc_local_price_coupons_epc_lkp where facility_id = '" + facility_id + "' and item_id = '" + upc + "';")
    * def local_price_coupons_epc_lkp_rs = cassandra_utility.executeQuery(cassandra_session, "delete from one_ppc_local_price_linked_offer_details_lkp where division_id = '" + division + "' and linked_offer_cd = '" + linked_offer_cd + "';")

    #Produce upsert_price_info in desp
    * karate.call('<api-event-call>', upsert_price_info_payload)

    #Validate store_prices record in table
    * def store_prices_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def store_prices_row = get[0] store_prices_list[?(@.effective_date == '2024-08-31T00:00:00Z')]
    Then match store_prices_row.item_id == upc
    * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match store_prices_row.average_weight_per_unit_vlu == "null"
    And match store_prices_row.buy_qty == "null"
    And match store_prices_row.calculated_promo_unit_price_amt == "null"
    And match store_prices_row.calculated_regular_unit_price_amt == "null"
    And match store_prices_row.cents_off_amt == 0.00
    And match store_prices_row.coupon_type_cd == ""
    And match store_prices_row.default_promo_desc == "null"
    And match store_prices_row.display_template_txt == "YellowTag"
    And match store_prices_row.e_vic_flag == "null"
    And match store_prices_row.electronic_article_surveillance_cd == "null"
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
    And match store_prices_row.event_type_cd == "<type-of-event>"
    And match store_prices_row.fee_links_cd == "0000"
    And match store_prices_row.fsa_flg == "<fsa_flg>"
    And match store_prices_row.get_qty == "null"
    And match store_prices_row.health_saving_account_flg == "null"
    And match store_prices_row.label_cd == "PFS1"
    And match store_prices_row.linked_offer_cd == linked_offer_cd
    And match store_prices_row.loyalty_flg == "L"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.pct_off_vlu == 0.0
    And match store_prices_row.price_required_flg == "N"
    And match store_prices_row.promo_default_description == "null"
    * def actual_promo_effective_ts = parser.parseDate(store_prices_row.promo_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_promo_effective_ts == promo_effective_date
    And match store_prices_row.promo_equalized_price_amt == 15.49
    And match store_prices_row.promo_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.promo_equalized_price_unit == "PER EACH"
    And match store_prices_row.promo_equivalized_unit_price == "null"
    * def actual_promo_expiration_ts = parser.parseDate(store_prices_row.promo_expiration_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_promo_expiration_ts == expiration_date
    And match store_prices_row.promo_nfor_cnt == 1
    And match store_prices_row.promo_price_amt == 15.49
    And match store_prices_row.promo_quantity_limit_vlu == 99
    And match store_prices_row.promo_secondary_description == "null"
    And match store_prices_row.quantity_required_flg == "N"
    * def actual_real_time_price_adjustment_effective_ts = parser.parseDate(store_prices_row.real_time_price_adjustment_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_real_time_price_adjustment_effective_ts == "9999-12-31"
    And match store_prices_row.real_time_price_adjustment_expiration_ts == "null"
    And match store_prices_row.recall_flg == "null"
    And match store_prices_row.reduced_price_amt == 0
    And match store_prices_row.reduced_qty_cnt ==0
    And match store_prices_row.reference_nfor_cnt == 1
    And match store_prices_row.reference_price_amt == "null"
    And match store_prices_row.regular_default_description == "null"
    * def actual_regular_effective_ts = parser.parseDate(store_prices_row.regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_regular_effective_ts == effective_date
    And match store_prices_row.regular_equalized_price_amt == 30.99
    And match store_prices_row.regular_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.regular_equivalized_unit_price == "null"
    And match store_prices_row.regular_expiration_ts == "null"
    And match store_prices_row.regular_nfor_cnt == 1
    And match store_prices_row.regular_price_amt == 30.99
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == "00"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == "merchandising-price"
    And match store_prices_row.tare_weight_cd == '0'
    And match store_prices_row.unit_factor_amt == 1.0
    And match store_prices_row.unit_of_measure == "EA"
    And match store_prices_row.unit_per_cd == "D"
    And match store_prices_row.unit_size_cd == "D"
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == "N"


    #Read and mock the test payload to overwrite the original record
    * def overwrite_upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info_regular_retail_only.json')
    * set overwrite_upsert_price_info_payload.upc = "0073468949241"
    * set overwrite_upsert_price_info_payload.effDate = "08/31/2022"
    * set overwrite_upsert_price_info_payload.loyaltyFlag = 'L'
    * set overwrite_upsert_price_info_payload.labelCode = 'PFS1'
    * set overwrite_upsert_price_info_payload.regularPrice = '14.99'
    * set overwrite_upsert_price_info_payload.promoPrice = '7.49'
    * set overwrite_upsert_price_info_payload.promoNFor = 1
    * set overwrite_upsert_price_info_payload.promoEffectiveDate = "08/31/2024"
    * set overwrite_upsert_price_info_payload.promoExpirationDate = "09/19/2024"
    * set overwrite_upsert_price_info_payload.maxCpnQty = 99
    * set overwrite_upsert_price_info_payload.cpnNo = '0010000011689'
    * set overwrite_upsert_price_info_payload.untFtrAm = 1
    * set overwrite_upsert_price_info_payload.referenceNFor = null
    * set overwrite_upsert_price_info_payload.untPrcSizeCd = "D"
    * set overwrite_upsert_price_info_payload.untOvdCd = "D"
    * set overwrite_upsert_price_info_payload.easCd = null

    #Produce upsert_price_info in desp
    * karate.call('<api-event-call>',  overwrite_upsert_price_info_payload)

    #Validate store_prices record in table
    * testUtility.sleep(2)
    * def store_prices_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def store_prices_row = get[0] store_prices_list[?(@.effective_date == '2024-08-31T00:00:00Z')]
    * def overwritten_store_prices_row = get[0] store_prices_list[?(@.effective_date == '2022-08-31T00:00:00Z')]
    Then match store_prices_row.item_id == upc
    And match overwritten_store_prices_row == []
    * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match store_prices_row.average_weight_per_unit_vlu == "null"
    And match store_prices_row.buy_qty == "null"
    And match store_prices_row.calculated_promo_unit_price_amt == "null"
    And match store_prices_row.calculated_regular_unit_price_amt == "null"
    And match store_prices_row.cents_off_amt == 0.00
    And match store_prices_row.coupon_type_cd == ""
    And match store_prices_row.default_promo_desc == "null"
    And match store_prices_row.display_template_txt == "YellowTag"
    And match store_prices_row.e_vic_flag == "null"
    And match store_prices_row.electronic_article_surveillance_cd == "null"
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
    And match store_prices_row.event_type_cd == "<type-of-event>"
    And match store_prices_row.fee_links_cd == "0000"
    And match store_prices_row.fsa_flg == "<fsa_flg>"
    And match store_prices_row.get_qty == "null"
    And match store_prices_row.health_saving_account_flg == "null"
    And match store_prices_row.label_cd == "PFS1"
    And match store_prices_row.linked_offer_cd == linked_offer_cd
    And match store_prices_row.loyalty_flg == "L"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.pct_off_vlu == 0.0
    And match store_prices_row.price_required_flg == "N"
    And match store_prices_row.promo_default_description == "null"
    * def actual_promo_effective_ts = parser.parseDate(store_prices_row.promo_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_promo_effective_ts == promo_effective_date
    And match store_prices_row.promo_equalized_price_amt == 15.49
    And match store_prices_row.promo_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.promo_equalized_price_unit == "PER EACH"
    And match store_prices_row.promo_equivalized_unit_price == "null"
    * def actual_promo_expiration_ts = parser.parseDate(store_prices_row.promo_expiration_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_promo_expiration_ts == expiration_date
    And match store_prices_row.promo_nfor_cnt == 1
    And match store_prices_row.promo_price_amt == 15.49
    And match store_prices_row.promo_quantity_limit_vlu == 99
    And match store_prices_row.promo_secondary_description == "null"
    And match store_prices_row.quantity_required_flg == "N"
    * def actual_real_time_price_adjustment_effective_ts = parser.parseDate(store_prices_row.real_time_price_adjustment_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_real_time_price_adjustment_effective_ts == "9999-12-31"
    And match store_prices_row.real_time_price_adjustment_expiration_ts == "null"
    And match store_prices_row.recall_flg == "null"
    And match store_prices_row.reduced_price_amt == 0
    And match store_prices_row.reduced_qty_cnt ==0
    And match store_prices_row.reference_nfor_cnt == 1
    And match store_prices_row.reference_price_amt == "null"
    And match store_prices_row.regular_default_description == "null"
    * def actual_regular_effective_ts = parser.parseDate(store_prices_row.regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_regular_effective_ts == effective_date
    And match store_prices_row.regular_equalized_price_amt == 30.99
    And match store_prices_row.regular_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.regular_equivalized_unit_price == "null"
    And match store_prices_row.regular_expiration_ts == "null"
    And match store_prices_row.regular_nfor_cnt == 1
    And match store_prices_row.regular_price_amt == 30.99
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == "00"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == "merchandising-price"
    And match store_prices_row.tare_weight_cd == '0'
    And match store_prices_row.unit_factor_amt == 1.0
    And match store_prices_row.unit_of_measure == "EA"
    And match store_prices_row.unit_per_cd == "D"
    And match store_prices_row.unit_size_cd == "D"
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == "N"

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})
    * def local_price_coupons_epc_lkp_rs = cassandra_utility.executeQuery(cassandra_session, "delete from one_ppc_local_price_coupons_epc_lkp where facility_id = '" + facility_id + "' and item_id = '" + upc + "';")
    * def local_price_coupons_epc_lkp_rs = cassandra_utility.executeQuery(cassandra_session, "delete from one_ppc_local_price_linked_offer_details_lkp where division_id = '" + division + "' and linked_offer_cd = '" + linked_offer_cd + "';")
    Examples:
      | api-event-call                        | type-of-event                   | fsa_flg |
      | upsert-price-info.feature             | STORE_PRICE_UPDATE_EVENT        | N       |
      | upsert-ace-immediate-event.feature    | STORE_PRICE_ACE_IMMEDIATE_EVENT | N       |
      | upsert-full-load-event.feature        | STORE_PRICE_FULL_LOAD_EVENT     | null    |


  @smoke @regression
  Scenario Outline: Validate that "loyaltyFlag", "labelCode", "promoPrice", "promoNFor", "promoEffectiveDate", "promoExpirationDate", "referencePriceAmt" and "referenceNFor" can be updated to a null value
    #Read and mock the test payload
    * def upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info_regular_retail_only.json')
    * set upsert_price_info_payload.upc = "9988774593002"
    * set upsert_price_info_payload.store = '014'
    * set upsert_price_info_payload.store = '00406'
    * set upsert_price_info_payload.loyaltyFlag = "L"
    * set upsert_price_info_payload.labelCode = 'R014'
    * set upsert_price_info_payload.regularPrice = '29.99'
    * set upsert_price_info_payload.promoPrice = '24.75'
    * set upsert_price_info_payload.promoNFor = '1'
    * set upsert_price_info_payload.promoEffectiveDate = '10/01/2024'
    * set upsert_price_info_payload.promoExpirationDate = '12/01/2024'
    * set upsert_price_info_payload.untFtrAm = 0
    * set upsert_price_info_payload.untPrcSizeCd = null
    * set upsert_price_info_payload.easCd = null
    * set upsert_price_info_payload.referencePriceAmt = "15.5"
    * set upsert_price_info_payload.referenceNFor = 3

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def upc = upsert_price_info_payload.upc
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_effective_date = parser.parseDate(upsert_price_info_payload.promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def expiration_date = parser.parseDate(upsert_price_info_payload.promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * print effective_date

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    * karate.call('<api-event-call>', upsert_price_info_payload)

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Validate store_prices record in table
    * def store_prices_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def store_prices_row = get[0] store_prices_list[?(@.effective_date == '2024-01-10T00:00:00Z')]
    * print store_prices_row
    Then match store_prices_row.item_id == upc
    * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match store_prices_row.average_weight_per_unit_vlu == "null"
    And match store_prices_row.buy_qty == "null"
    And match store_prices_row.calculated_promo_unit_price_amt == "null"
    And match store_prices_row.calculated_regular_unit_price_amt == "null"
    And match store_prices_row.coupon_type_cd == ""
    And match store_prices_row.default_promo_desc == "null"
    And match store_prices_row.display_template_txt == "WhiteTag"
    And match store_prices_row.e_vic_flag == "null"
    And match store_prices_row.electronic_article_surveillance_cd == "null"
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
    And match store_prices_row.event_type_cd == "<type-of-event>"
    And match store_prices_row.fee_links_cd == "0000"
    And match store_prices_row.fsa_flg == "<fsa_flg>"
    And match store_prices_row.get_qty == "null"
    And match store_prices_row.health_saving_account_flg == "null"
    And match store_prices_row.label_cd == "R014"
    And match store_prices_row.linked_offer_cd == ""
    And match store_prices_row.loyalty_flg == "L"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.pct_off_vlu == 0
    And match store_prices_row.price_required_flg == "N"
    And match store_prices_row.promo_default_description == "null"
    * def actual_promo_effective_ts = parser.parseDate(store_prices_row.promo_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_promo_effective_ts == promo_effective_date
    And match store_prices_row.promo_equalized_price_amt == "null"
    And match store_prices_row.promo_equalized_price_denomination == "null"
    And match store_prices_row.promo_equalized_price_unit == "null"
    And match store_prices_row.promo_equivalized_unit_price == "null"
    * def actual_promo_expiration_ts = parser.parseDate(store_prices_row.promo_expiration_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_promo_expiration_ts == expiration_date
    And match store_prices_row.promo_nfor_cnt == 1
    And match store_prices_row.promo_price_amt == 24.75
    And match store_prices_row.promo_quantity_limit_vlu == "null"
    And match store_prices_row.promo_secondary_description == "null"
    And match store_prices_row.quantity_required_flg == "N"
    * def actual_real_time_price_adjustment_effective_ts = parser.parseDate(store_prices_row.real_time_price_adjustment_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_real_time_price_adjustment_effective_ts == "9999-12-31"
    And match store_prices_row.real_time_price_adjustment_expiration_ts == "null"
    And match store_prices_row.recall_flg == "null"
    And match store_prices_row.reduced_price_amt == 0
    And match store_prices_row.reduced_qty_cnt == 0
    And match store_prices_row.reference_price_amt == 15.5
    And match store_prices_row.regular_default_description == "null"
    * def actual_regular_effective_ts = parser.parseDate(store_prices_row.regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_regular_effective_ts == effective_date
    And match store_prices_row.regular_equalized_price_amt == "null"
    And match store_prices_row.regular_equalized_price_denomination == "null"
    And match store_prices_row.regular_equalized_price_unit == "null"
    And match store_prices_row.regular_equivalized_unit_price == "null"
    And match store_prices_row.regular_expiration_ts == "null"
    And match store_prices_row.regular_nfor_cnt == 1
    And match store_prices_row.regular_price_amt == 29.99
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == "00"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == "merchandising-price"
    And match store_prices_row.tare_weight_cd == "0"
    And match store_prices_row.unit_factor_amt == 0
    And match store_prices_row.unit_of_measure == "null"
    And match store_prices_row.unit_per_cd == "D"
    And match store_prices_row.unit_size_cd == "null"
    And match store_prices_row.reference_nfor_cnt == 3
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == "N"

    #Fetch message from Output topic
    #Validate of the json message

    #Read and mock the second test payload to overwrite the fields to a "null" value
    * def upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info_regular_retail_only.json')
    * set upsert_price_info_payload.upc = "9988774593002"
    * set upsert_price_info_payload.store = '014'
    * set upsert_price_info_payload.store = '00406'
    * set upsert_price_info_payload.loyaltyFlag = null
    * set upsert_price_info_payload.labelCode = null
    * set upsert_price_info_payload.regularPrice = '29.99'
    * set upsert_price_info_payload.promoPrice = null
    * set upsert_price_info_payload.promoNFor = null
    * set upsert_price_info_payload.promoEffectiveDate = null
    * set upsert_price_info_payload.promoExpirationDate = null
    * set upsert_price_info_payload.untFtrAm = 0
    * set upsert_price_info_payload.untPrcSizeCd = null
    * set upsert_price_info_payload.easCd = null
    * set upsert_price_info_payload.referencePriceAmt = null
    * set upsert_price_info_payload.referenceNFor = null

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def upc = upsert_price_info_payload.upc
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * print effective_date

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    * karate.call('<api-event-call>', upsert_price_info_payload)

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Validate store_prices record in table
    * def store_prices_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def store_prices_row = get[0] store_prices_list[?(@.effective_date == '2024-01-10T00:00:00Z')]
    * print store_prices_row
    Then match store_prices_row.item_id == upc
    * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match store_prices_row.average_weight_per_unit_vlu == "null"
    And match store_prices_row.buy_qty == "null"
    And match store_prices_row.calculated_promo_unit_price_amt == "null"
    And match store_prices_row.calculated_regular_unit_price_amt == "null"
    And match store_prices_row.coupon_type_cd == ""
    And match store_prices_row.default_promo_desc == "null"
    And match store_prices_row.display_template_txt == "WhiteTag"
    And match store_prices_row.e_vic_flag == "null"
    And match store_prices_row.electronic_article_surveillance_cd == "null"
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
    And match store_prices_row.event_type_cd == "<type-of-event>"
    And match store_prices_row.fee_links_cd == "0000"
    And match store_prices_row.fsa_flg == "<fsa_flg>"
    And match store_prices_row.get_qty == "null"
    And match store_prices_row.health_saving_account_flg == "null"
    And match store_prices_row.label_cd == "null"
    And match store_prices_row.linked_offer_cd == ""
    And match store_prices_row.loyalty_flg == "null"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.pct_off_vlu == 0
    And match store_prices_row.price_required_flg == "N"
    And match store_prices_row.promo_default_description == "null"
    And match store_prices_row.promo_effective_ts == "null"
    And match store_prices_row.promo_equalized_price_amt == "null"
    And match store_prices_row.promo_equalized_price_denomination == "null"
    And match store_prices_row.promo_equalized_price_unit == "null"
    And match store_prices_row.promo_equivalized_unit_price == "null"
    And match store_prices_row.promo_expiration_ts == "null"
    And match store_prices_row.promo_nfor_cnt == "null"
    And match store_prices_row.promo_price_amt == "null"
    And match store_prices_row.promo_quantity_limit_vlu == "null"
    And match store_prices_row.promo_secondary_description == "null"
    And match store_prices_row.quantity_required_flg == "N"
    * def actual_real_time_price_adjustment_effective_ts = parser.parseDate(store_prices_row.real_time_price_adjustment_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_real_time_price_adjustment_effective_ts == "9999-12-31"
    And match store_prices_row.real_time_price_adjustment_expiration_ts == "null"
    And match store_prices_row.recall_flg == "null"
    And match store_prices_row.reduced_price_amt == 0
    And match store_prices_row.reduced_qty_cnt == 0
    And match store_prices_row.reference_price_amt == "null"
    And match store_prices_row.regular_default_description == "null"
    * def actual_regular_effective_ts = parser.parseDate(store_prices_row.regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_regular_effective_ts == effective_date
    And match store_prices_row.regular_equalized_price_amt == "null"
    And match store_prices_row.regular_equalized_price_denomination == "null"
    And match store_prices_row.regular_equalized_price_unit == "null"
    And match store_prices_row.regular_equivalized_unit_price == "null"
    And match store_prices_row.regular_expiration_ts == "null"
    And match store_prices_row.regular_nfor_cnt == 1
    And match store_prices_row.regular_price_amt == 29.99
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == "00"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == "merchandising-price"
    And match store_prices_row.tare_weight_cd == "0"
    And match store_prices_row.unit_factor_amt == 0
    And match store_prices_row.unit_of_measure == "null"
    And match store_prices_row.unit_per_cd == "D"
    And match store_prices_row.unit_size_cd == "null"
    And match store_prices_row.reference_nfor_cnt == "null"
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == "N"

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})

    #Validate no records found in store_prices
    * def delete_store_prices_list = cassandra_utility.query(cassandra_session, "select count(*) from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def delete_store_prices_row = get[0] delete_store_prices_list[0:]
    And match delete_store_prices_row.count == 0

    Examples:
      | api-event-call                        | type-of-event                   | fsa_flg |
      | upsert-price-info.feature             | STORE_PRICE_UPDATE_EVENT        | N       |
      | upsert-ace-immediate-event.feature    | STORE_PRICE_ACE_IMMEDIATE_EVENT | N       |
      | upsert-full-load-event.feature        | STORE_PRICE_FULL_LOAD_EVENT     | null    |

  @smoke @regression
  Scenario Outline: Validate that "cpnNo", "untFtrAm", "untPrcSizeCd"untOvdCd", "easCd", "wicFl", "depPluNo", "prcReqFl", "itmReqFl", "newTareCd",  "rstSlsCd" and "fsaFl" can be updated to a null value
    #Read and mock the test payload
    * def upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info_regular_retail_only.json')
    * set upsert_price_info_payload.upc = "9988774593002"
    * set upsert_price_info_payload.store = '014'
    * set upsert_price_info_payload.store = '00406'
    * set upsert_price_info_payload.loyaltyFlag = "L"
    * set upsert_price_info_payload.labelCode = 'R014'
    * set upsert_price_info_payload.regularPrice = '29.99'
    * set upsert_price_info_payload.cpnNo = 527353
    * set upsert_price_info_payload.untFtrAm = 10
    * set upsert_price_info_payload.untPrcSizeCd = "D"
    * set upsert_price_info_payload.untOvdCd = "A"
    * set upsert_price_info_payload.easCd = "S"
    * set upsert_price_info_payload.wicFl = "Y"
    * set upsert_price_info_payload.depPluNo = "1234"
    * set upsert_price_info_payload.prcReqFl = "N"
    * set upsert_price_info_payload.itmReqFl = "N"
    * set upsert_price_info_payload.newTareCd = 15
    * set upsert_price_info_payload.rstSlsCd = 10
    * set upsert_price_info_payload.fsaFl = "N"


    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def upc = upsert_price_info_payload.upc
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * print effective_date

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    * karate.call('<api-event-call>', upsert_price_info_payload)

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Validate store_prices record in table
    * def store_prices_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def store_prices_row = get[0] store_prices_list[?(@.effective_date == '2024-01-10T00:00:00Z')]
    * print store_prices_row
    Then match store_prices_row.item_id == upc
    * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match store_prices_row.average_weight_per_unit_vlu == "null"
    And match store_prices_row.buy_qty == "null"
    And match store_prices_row.calculated_promo_unit_price_amt == "null"
    And match store_prices_row.calculated_regular_unit_price_amt == "null"
    And match store_prices_row.coupon_type_cd == ""
    And match store_prices_row.default_promo_desc == "null"
    And match store_prices_row.display_template_txt == "WhiteTag"
    And match store_prices_row.e_vic_flag == "null"
    And match store_prices_row.electronic_article_surveillance_cd == "S"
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
    And match store_prices_row.event_type_cd == "<type-of-event>"
    And match store_prices_row.fee_links_cd == "1234"
    And match store_prices_row.fsa_flg == "<fsa_flg>"
    And match store_prices_row.get_qty == "null"
    And match store_prices_row.health_saving_account_flg == "null"
    And match store_prices_row.label_cd == "R014"
    And match store_prices_row.linked_offer_cd == "527353"
    And match store_prices_row.loyalty_flg == "L"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.pct_off_vlu == 0
    And match store_prices_row.price_required_flg == "N"
    And match store_prices_row.promo_default_description == "null"
    And match store_prices_row.promo_effective_ts == "null"
    And match store_prices_row.promo_equalized_price_amt == "null"
    And match store_prices_row.promo_equalized_price_denomination == "null"
    And match store_prices_row.promo_equalized_price_unit == "null"
    And match store_prices_row.promo_equivalized_unit_price == "null"
    And match store_prices_row.promo_expiration_ts == "null"
    And match store_prices_row.promo_nfor_cnt == "null"
    And match store_prices_row.promo_price_amt == "null"
    And match store_prices_row.promo_quantity_limit_vlu == "null"
    And match store_prices_row.promo_secondary_description == "null"
    And match store_prices_row.quantity_required_flg == "N"
    * def actual_real_time_price_adjustment_effective_ts = parser.parseDate(store_prices_row.real_time_price_adjustment_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_real_time_price_adjustment_effective_ts == "9999-12-31"
    And match store_prices_row.real_time_price_adjustment_expiration_ts == "null"
    And match store_prices_row.recall_flg == "null"
    And match store_prices_row.reduced_price_amt == 0
    And match store_prices_row.reduced_qty_cnt == 0
    And match store_prices_row.reference_price_amt == "null"
    And match store_prices_row.regular_default_description == "null"
    * def actual_regular_effective_ts = parser.parseDate(store_prices_row.regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_regular_effective_ts == effective_date
    And match store_prices_row.regular_equalized_price_amt == 3
    And match store_prices_row.regular_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.regular_equalized_price_unit == "PER OUNCE"
    And match store_prices_row.regular_equivalized_unit_price == "null"
    And match store_prices_row.regular_expiration_ts == "null"
    And match store_prices_row.regular_nfor_cnt == 1
    And match store_prices_row.regular_price_amt == 29.99
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == "10"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == "merchandising-price"
    And match store_prices_row.tare_weight_cd == "15"
    And match store_prices_row.unit_factor_amt == 10.0
    And match store_prices_row.unit_of_measure == "null"
    And match store_prices_row.unit_per_cd == "A"
    And match store_prices_row.unit_size_cd == "D"
    And match store_prices_row.reference_nfor_cnt == 1
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == "Y"

    #Fetch message from Output topic
    #Validate of the json message

    #Read and mock the second test payload to overwrite the fields to a "null" value
    * def upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info_regular_retail_only.json')
    * set upsert_price_info_payload.upc = "9988774593002"
    * set upsert_price_info_payload.store = '014'
    * set upsert_price_info_payload.store = '00406'
    * set upsert_price_info_payload.loyaltyFlag = "L"
    * set upsert_price_info_payload.labelCode = 'R014'
    * set upsert_price_info_payload.regularPrice = '29.99'
    * set upsert_price_info_payload.cpnNo = null
    * set upsert_price_info_payload.untFtrAm = null
    * set upsert_price_info_payload.untPrcSizeCd = null
    * set upsert_price_info_payload.untOvdCd = null
    * set upsert_price_info_payload.easCd = null
    * set upsert_price_info_payload.wicFl = null
    * set upsert_price_info_payload.depPluNo = null
    * set upsert_price_info_payload.prcReqFl = null
    * set upsert_price_info_payload.itmReqFl = null
    * set upsert_price_info_payload.newTareCd = null
    * set upsert_price_info_payload.rstSlsCd = null
    * set upsert_price_info_payload.fsaFl = null

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def upc = upsert_price_info_payload.upc
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * print effective_date

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    * karate.call('<api-event-call>', upsert_price_info_payload)

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Validate store_prices record in table
    * def store_prices_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def store_prices_row = get[0] store_prices_list[?(@.effective_date == '2024-01-10T00:00:00Z')]
    * print store_prices_row
    Then match store_prices_row.item_id == upc
    * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match store_prices_row.average_weight_per_unit_vlu == "null"
    And match store_prices_row.buy_qty == "null"
    And match store_prices_row.calculated_promo_unit_price_amt == "null"
    And match store_prices_row.calculated_regular_unit_price_amt == "null"
    And match store_prices_row.coupon_type_cd == ""
    And match store_prices_row.default_promo_desc == "null"
    And match store_prices_row.display_template_txt == "WhiteTag"
    And match store_prices_row.e_vic_flag == "null"
    And match store_prices_row.electronic_article_surveillance_cd == "null"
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
    And match store_prices_row.event_type_cd == "<type-of-event>"
    And match store_prices_row.fee_links_cd == "null"
    And match store_prices_row.fsa_flg == "null"
    And match store_prices_row.get_qty == "null"
    And match store_prices_row.health_saving_account_flg == "null"
    And match store_prices_row.label_cd == "R014"
    And match store_prices_row.linked_offer_cd == ""
    And match store_prices_row.loyalty_flg == "L"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.pct_off_vlu == 0
    And match store_prices_row.price_required_flg == "null"
    And match store_prices_row.promo_default_description == "null"
    And match store_prices_row.promo_effective_ts == "null"
    And match store_prices_row.promo_equalized_price_amt == "null"
    And match store_prices_row.promo_equalized_price_denomination == "null"
    And match store_prices_row.promo_equalized_price_unit == "null"
    And match store_prices_row.promo_equivalized_unit_price == "null"
    And match store_prices_row.promo_expiration_ts == "null"
    And match store_prices_row.promo_nfor_cnt == "null"
    And match store_prices_row.promo_price_amt == "null"
    And match store_prices_row.promo_quantity_limit_vlu == "null"
    And match store_prices_row.promo_secondary_description == "null"
    And match store_prices_row.quantity_required_flg == "null"
    * def actual_real_time_price_adjustment_effective_ts = parser.parseDate(store_prices_row.real_time_price_adjustment_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_real_time_price_adjustment_effective_ts == "9999-12-31"
    And match store_prices_row.real_time_price_adjustment_expiration_ts == "null"
    And match store_prices_row.recall_flg == "null"
    And match store_prices_row.reduced_price_amt == 0
    And match store_prices_row.reduced_qty_cnt == 0
    And match store_prices_row.reference_price_amt == "null"
    And match store_prices_row.regular_default_description == "null"
    * def actual_regular_effective_ts = parser.parseDate(store_prices_row.regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_regular_effective_ts == effective_date
    And match store_prices_row.regular_equalized_price_amt == "null"
    And match store_prices_row.regular_equalized_price_denomination == "null"
    And match store_prices_row.regular_equalized_price_unit == "null"
    And match store_prices_row.regular_equivalized_unit_price == "null"
    And match store_prices_row.regular_expiration_ts == "null"
    And match store_prices_row.regular_nfor_cnt == 1
    And match store_prices_row.regular_price_amt == 29.99
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == "null"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == "merchandising-price"
    And match store_prices_row.tare_weight_cd == "null"
    And match store_prices_row.unit_factor_amt == "null"
    And match store_prices_row.unit_of_measure == "null"
    And match store_prices_row.unit_per_cd == "null"
    And match store_prices_row.unit_size_cd == "null"
    And match store_prices_row.reference_nfor_cnt == 1
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == "null"

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})

    #Validate no records found in store_prices
    * def delete_store_prices_list = cassandra_utility.query(cassandra_session, "select count(*) from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def delete_store_prices_row = get[0] delete_store_prices_list[0:]
    And match delete_store_prices_row.count == 0

    Examples:
      | api-event-call                        | type-of-event                   | fsa_flg |
      | upsert-price-info.feature             | STORE_PRICE_UPDATE_EVENT        | N       |
      | upsert-ace-immediate-event.feature    | STORE_PRICE_ACE_IMMEDIATE_EVENT | N       |
      | upsert-full-load-event.feature        | STORE_PRICE_FULL_LOAD_EVENT     | null    |
