Feature: posh consumer
  Background:
    * configure ssl = true
    #* def Cassandra_Java = Java.type('com.krogerqa.karatecentral.db.Cassandra')
    * def cassandra_utility = Java.type('com.krogerqa.oneppc.utils.CassandraUtility')
    #* def Convert_ResultSet = Java.type('com.krogerqa.karatecentral.db.CassandraResultSetConverter')
    * def cassandra_session = cassandra_utility.getCassandraSession( cassandra_db_host, 9042, cassandra_db_name,  cassandra_db_user,  cassandra_db_password )
    * def Json_Assert = Java.type('com.krogerqa.karatecentral.utilities.jsonXAssert')
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def testUtility = Java.type('com.krogerqa.oneppc.utils.TestUtility')


  @smoke @regression
  Scenario Outline: upsert_price_info and delete_price_info events for item on regular retail
    * def upsert_price_info_payload =
      """
      {
        "eventHeader": {
          "id": "2fe96b86-a172-4b79-9075-6f4da58cb978",
          "time": 1722365074864,
          "type": "UPSERT_PRICE_INFO",
          "source": "POSH"
        },
        "upc": "0000000021200",
        "division": "018",
        "store": "00038",
        "effDate": "08/01/2024",
        "orderBy": null,
        "sellBy": "Unit",
        "loyaltyFlag": null,
        "labelCode": "R018",
        "regularPrice": "22.95",
        "regularNFor": "01",
        "promoPrice": null,
        "promoNFor": null,
        "promoEffectiveDate": null,
        "promoExpirationDate": null,
        "maxCpnQty": null,
        "cpnNo": null,
        "untFtrAm": 0,
        "untPrcSizeCd": null,
        "untOvdCd": null,
        "easCd": null,
        "wicFl": "N",
        "depPluNo": "0000",
        "detLoyWgtCd": null,
        "prcReqFl": "N",
        "itmReqFl": "N",
        "newTareCd": "0",
        "rstSlsCd": "00",
        "fsaFl": "N",
        "referencePriceAmt": "0.0",
        "referenceNFor": 5,
        "upcType": "BASE"
      }
      """
    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def upc = upsert_price_info_payload.upc
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    * karate.call('<api-event-call>', upsert_price_info_payload)

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.executeQuery(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';", 2, 1)
    #* def dlt_facility_id_xref_list = Convert_ResultSet.convertCassandraResultSetToJson(dlt_facility_id_xref_rs)
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Validate store_prices record in table
    #* testUtility.sleep(1)
    * def store_prices_list = cassandra_utility.executeQuery(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;", 2, 1)
    #* def store_prices_list = Convert_ResultSet.convertCassandraResultSetToJson(store_prices_resultset)
    * def store_prices_row = get[0] store_prices_list[?(@.effective_date == '2024-08-01T00:00:00Z')]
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
    And match store_prices_row.fee_links_cd == "<fee_links_cd>"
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
    And match store_prices_row.unit_of_measure == "EA"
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
    #* testUtility.sleep(1)
    * def delete_store_prices_list = cassandra_utility.executeQuery(cassandra_session, "select count(*) from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;", 2, 1)
    #* def delete_store_prices_list = Convert_ResultSet.convertCassandraResultSetToJson(delete_store_prices_resultset)
    * def delete_store_prices_row = get[0] delete_store_prices_list[0:]
    And match delete_store_prices_row.count == 0

    Examples:
      | api-event-call                        | type-of-event                   | fsa_flg | fee_links_cd |
      | upsert-price-info.feature             | STORE_PRICE_UPDATE_EVENT        | N       | 0000         |
      | upsert-ace-immediate-event.feature    | STORE_PRICE_ACE_IMMEDIATE_EVENT | N       | null         |
      | upsert-full-load-event.feature        | STORE_PRICE_FULL_LOAD_EVENT     | null    | 0000         |

  @smoke @regression
  Scenario Outline: upsert_price_info event flow for item linked to percent off promo
    * def upsert_price_info_payload =
      """
      {
        "eventHeader": {
          "id": "c888182d-8bb7-4430-8435-34a0a5562113",
          "time": 1722365479378,
          "type": "UPSERT_PRICE_INFO",
          "source": "POSH"
        },
        "upc": "0002572545882",
        "division": "018",
        "store": "00038",
        "effDate": "09/18/2024",
        "orderBy": null,
        "sellBy": "Unit",
        "loyaltyFlag": "L",
        "labelCode": "PFS1",
        "regularPrice": "34.99",
        "regularNFor": "01",
        "promoPrice": "24.49",
        "promoNFor": 1,
        "promoEffectiveDate": "01/24/2024",
        "promoExpirationDate": "10/16/2024",
        "maxCpnQty": 99,
        "cpnNo": "0010000000001",
        "untFtrAm": 0,
        "untPrcSizeCd": null,
        "untOvdCd": null,
        "easCd": null,
        "wicFl": "N",
        "depPluNo": "0000",
        "detLoyWgtCd": "N",
        "prcReqFl": "N",
        "itmReqFl": "N",
        "newTareCd": "0",
        "rstSlsCd": "00",
        "fsaFl": "N",
        "referencePriceAmt": "0.0",
        "upcType": "BASE"
      }
      """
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
    * def dlt_facility_id_xref_rs = Cassandra_Java.executeQuery(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_list = Convert_ResultSet.convertCassandraResultSetToJson(dlt_facility_id_xref_rs)
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})
    * def local_price_coupons_epc_lkp_rs = Cassandra_Java.executeQuery(cassandra_session, "delete from one_ppc_local_price_coupons_epc_lkp where facility_id = '" + facility_id + "' and item_id = '" + upc + "';")
    * def local_price_coupons_epc_lkp_rs = Cassandra_Java.executeQuery(cassandra_session, "delete from one_ppc_local_price_coupons_lkp where facility_id = '" + facility_id + "' and coupon_id = '" + linked_offer_cd + "' and effective_date > '" + effective_date_minus_day + "' and effective_date < '" + effective_date_plus_day + "';")
    * def local_price_coupons_epc_lkp_rs = Cassandra_Java.executeQuery(cassandra_session, "delete from one_ppc_local_price_linked_offer_details_lkp where division_id = '" + division + "' and linked_offer_cd = '" + linked_offer_cd + "';")

    #Produce upsert_price_info in desp
    * karate.call('<api-event-call>', upsert_price_info_payload)

    #Validate store_prices record in table
    * testUtility.sleep(1)
    * def store_prices_resultset = Cassandra_Java.executeQuery(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def store_prices_list = Convert_ResultSet.convertCassandraResultSetToJson(store_prices_resultset)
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
    And match store_prices_row.fee_links_cd == "<fee_links_cd>"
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
    And match store_prices_row.regular_price_amt == 34.99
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
    * def local_price_coupons_epc_lkp_rs = Cassandra_Java.executeQuery(cassandra_session, "delete from one_ppc_local_price_coupons_epc_lkp where facility_id = '" + facility_id + "' and item_id = '" + upc + "';")
    * def local_price_coupons_epc_lkp_rs = Cassandra_Java.executeQuery(cassandra_session, "delete from one_ppc_local_price_coupons_lkp where facility_id = '" + facility_id + "' and coupon_id = '" + linked_offer_cd + "' and effective_date > '" + effective_date_minus_day + "' and effective_date < '" + effective_date_plus_day + "';")
    * def local_price_coupons_epc_lkp_rs = Cassandra_Java.executeQuery(cassandra_session, "delete from one_ppc_local_price_linked_offer_details_lkp where division_id = '" + division + "' and linked_offer_cd = '" + linked_offer_cd + "';")

    Examples:
      | api-event-call                        | type-of-event                   | fsa_flg | fee_links_cd |
      | upsert-price-info.feature             | STORE_PRICE_UPDATE_EVENT        | N       | 0000         |
      | upsert-ace-immediate-event.feature    | STORE_PRICE_ACE_IMMEDIATE_EVENT | N       | null         |
      | upsert-full-load-event.feature        | STORE_PRICE_FULL_LOAD_EVENT     | null    | 0000         |

  @smoke @regression
  Scenario: upsert_price_info event flow for item linked to BOGO promo and loyalty flag B
    * def upsert_price_info_payload =
      """
      {
        "eventHeader": {
          "id": "556b13d1-5fb2-426d-96b1-52e9f2558102",
          "time": 1722371805715,
          "type": "UPSERT_PRICE_INFO",
          "source": "POSH"
        },
        "upc": "0007570615100",
        "division": "018",
        "store": "00038",
        "effDate": "08/07/2024",
        "orderBy": null,
        "sellBy": "Unit",
        "loyaltyFlag": "B",
        "labelCode": "CLBO",
        "regularPrice": "8.99",
        "regularNFor": "01",
        "promoPrice": "8.99",
        "promoNFor": 2,
        "promoEffectiveDate": "08/07/2024",
        "promoExpirationDate": "08/14/2030",
        "maxCpnQty": 99,
        "cpnNo": "0010000000002",
        "untFtrAm": 20.8,
        "untPrcSizeCd": "A",
        "untOvdCd": "A",
        "easCd": null,
        "wicFl": "N",
        "depPluNo": "0000",
        "detLoyWgtCd": "N",
        "prcReqFl": "N",
        "itmReqFl": "N",
        "newTareCd": "0",
        "rstSlsCd": "00",
        "fsaFl": "N",
        "referencePriceAmt": "0.0",
        "upcType": "BASE"
      }
      """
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
    * def dlt_facility_id_xref_rs = Cassandra_Java.executeQuery(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_list = Convert_ResultSet.convertCassandraResultSetToJson(dlt_facility_id_xref_rs)
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})
    * def local_price_coupons_epc_lkp_rs = Cassandra_Java.executeQuery(cassandra_session, "delete from one_ppc_local_price_coupons_epc_lkp where facility_id = '" + facility_id + "' and item_id = '" + upc + "';")
    * def local_price_coupons_epc_lkp_rs = Cassandra_Java.executeQuery(cassandra_session, "delete from one_ppc_local_price_coupons_lkp where facility_id = '" + facility_id + "' and coupon_id = '" + linked_offer_cd + "' and effective_date > '" + effective_date_minus_day + "' and effective_date < '" + effective_date_plus_day + "';")
    * def local_price_coupons_epc_lkp_rs = Cassandra_Java.executeQuery(cassandra_session, "delete from one_ppc_local_price_linked_offer_details_lkp where division_id = '" + division + "' and linked_offer_cd = '" + linked_offer_cd + "';")

    #Produce upsert_price_info in desp
    * karate.call('upsert-price-info.feature', upsert_price_info_payload)

    #Validate store_prices record in table
    * testUtility.sleep(1)
    * def store_prices_resultset = Cassandra_Java.executeQuery(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def store_prices_list = Convert_ResultSet.convertCassandraResultSetToJson(store_prices_resultset)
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
    * def local_price_coupons_epc_lkp_rs = Cassandra_Java.executeQuery(cassandra_session, "delete from one_ppc_local_price_coupons_epc_lkp where facility_id = '" + facility_id + "' and item_id = '" + upc + "';")
    * def local_price_coupons_epc_lkp_rs = Cassandra_Java.executeQuery(cassandra_session, "delete from one_ppc_local_price_coupons_lkp where facility_id = '" + facility_id + "' and coupon_id = '" + linked_offer_cd + "' and effective_date > '" + effective_date_minus_day + "' and effective_date < '" + effective_date_plus_day + "';")
    * def local_price_coupons_epc_lkp_rs = Cassandra_Java.executeQuery(cassandra_session, "delete from one_ppc_local_price_linked_offer_details_lkp where division_id = '" + division + "' and linked_offer_cd = '" + linked_offer_cd + "';")

  @smoke @regression
  Scenario: upsert_price_info event flow for item linked to Cents promo and loyalty flag L
    * def upsert_price_info_payload =
      """
      {
        "eventHeader": {
          "id": "be73835b-0091-4324-8648-1ffe277415fb",
          "time": 1722372271909,
          "type": "UPSERT_PRICE_INFO",
          "source": "POSH"
        },
        "upc": "0004126000324",
        "division": "018",
        "store": "00038",
        "effDate": "08/26/2024",
        "orderBy": null,
        "sellBy": "Unit",
        "loyaltyFlag": "L",
        "labelCode": "PFS1",
        "regularPrice": "3.79",
        "regularNFor": "01",
        "promoPrice": "3.29",
        "promoNFor": 1,
        "promoEffectiveDate": "08/10/2024",
        "promoExpirationDate": "09/04/2030",
        "maxCpnQty": 99,
        "cpnNo": "0010000000003",
        "untFtrAm": 1,
        "untPrcSizeCd": "D",
        "untOvdCd": "D",
        "easCd": null,
        "wicFl": "N",
        "depPluNo": "0000",
        "detLoyWgtCd": "N",
        "prcReqFl": "N",
        "itmReqFl": "N",
        "newTareCd": "0",
        "rstSlsCd": "00",
        "fsaFl": "N",
        "referencePriceAmt": "0.0",
        "upcType": "BASE"
      }
      """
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
    * def dlt_facility_id_xref_rs = Cassandra_Java.executeQuery(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_list = Convert_ResultSet.convertCassandraResultSetToJson(dlt_facility_id_xref_rs)
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})
    * def local_price_coupons_epc_lkp_rs = Cassandra_Java.executeQuery(cassandra_session, "delete from one_ppc_local_price_coupons_epc_lkp where facility_id = '" + facility_id + "' and item_id = '" + upc + "';")
    * def local_price_coupons_epc_lkp_rs = Cassandra_Java.executeQuery(cassandra_session, "delete from one_ppc_local_price_coupons_lkp where facility_id = '" + facility_id + "' and coupon_id = '" + linked_offer_cd + "' and effective_date > '" + effective_date_minus_day + "' and effective_date < '" + effective_date_plus_day + "';")
    * def local_price_coupons_epc_lkp_rs = Cassandra_Java.executeQuery(cassandra_session, "delete from one_ppc_local_price_linked_offer_details_lkp where division_id = '" + division + "' and linked_offer_cd = '" + linked_offer_cd + "';")

    #Produce upsert_price_info in desp
    * karate.call('upsert-price-info.feature', upsert_price_info_payload)

    #Validate store_prices record in table
    * testUtility.sleep(1)
    * def store_prices_resultset = Cassandra_Java.executeQuery(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def store_prices_list = Convert_ResultSet.convertCassandraResultSetToJson(store_prices_resultset)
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
    * def local_price_coupons_epc_lkp_rs = Cassandra_Java.executeQuery(cassandra_session, "delete from one_ppc_local_price_coupons_epc_lkp where facility_id = '" + facility_id + "' and item_id = '" + upc + "';")
    * def local_price_coupons_epc_lkp_rs = Cassandra_Java.executeQuery(cassandra_session, "delete from one_ppc_local_price_coupons_lkp where facility_id = '" + facility_id + "' and coupon_id = '" + linked_offer_cd + "' and effective_date > '" + effective_date_minus_day + "' and effective_date < '" + effective_date_plus_day + "';")
    * def local_price_coupons_epc_lkp_rs = Cassandra_Java.executeQuery(cassandra_session, "delete from one_ppc_local_price_linked_offer_details_lkp where division_id = '" + division + "' and linked_offer_cd = '" + linked_offer_cd + "';")

  @smoke @regression
  Scenario: upsert_price_info event flow for item linked to BOGO promo and loyalty flag L
    * def upsert_price_info_payload =
      """
      {
        "eventHeader": {
          "id": "d33a874b-b8c7-4a2d-8b67-0839e894b5f0",
          "time": 1722369726148,
          "type": "UPSERT_PRICE_INFO",
          "source": "POSH"
        },
        "upc": "0003400029005",
        "division": "018",
        "store": "00038",
        "effDate": "08/12/2024",
        "orderBy": null,
        "sellBy": "Unit",
        "loyaltyFlag": "L",
        "labelCode": "PFS1",
        "regularPrice": "6.99",
        "regularNFor": "01",
        "promoPrice": "13.98",
        "promoNFor": 3,
        "promoEffectiveDate": "08/07/2024",
        "promoExpirationDate": "08/14/2030",
        "maxCpnQty": 99,
        "cpnNo": "0010000000004",
        "untFtrAm": 9.3,
        "untPrcSizeCd": "A",
        "untOvdCd": "A",
        "easCd": null,
        "wicFl": "N",
        "depPluNo": "0000",
        "detLoyWgtCd": "N",
        "prcReqFl": "N",
        "itmReqFl": "N",
        "newTareCd": "0",
        "rstSlsCd": "00",
        "fsaFl": "N",
        "referencePriceAmt": "0.0",
        "upcType": "BASE"
      }
      """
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
    * def dlt_facility_id_xref_rs = Cassandra_Java.executeQuery(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_list = Convert_ResultSet.convertCassandraResultSetToJson(dlt_facility_id_xref_rs)
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})
    * def local_price_coupons_epc_lkp_rs = Cassandra_Java.executeQuery(cassandra_session, "delete from one_ppc_local_price_coupons_epc_lkp where facility_id = '" + facility_id + "' and item_id = '" + upc + "';")
    * def local_price_coupons_epc_lkp_rs = Cassandra_Java.executeQuery(cassandra_session, "delete from one_ppc_local_price_coupons_lkp where facility_id = '" + facility_id + "' and coupon_id = '" + linked_offer_cd + "' and effective_date > '" + effective_date_minus_day + "' and effective_date < '" + effective_date_plus_day + "';")
    * def local_price_coupons_epc_lkp_rs = Cassandra_Java.executeQuery(cassandra_session, "delete from one_ppc_local_price_linked_offer_details_lkp where division_id = '" + division + "' and linked_offer_cd = '" + linked_offer_cd + "';")

    #Produce upsert_price_info in desp
    * karate.call('upsert-price-info.feature', upsert_price_info_payload)

    #Validate store_prices record in table
    * testUtility.sleep(1)
    * def store_prices_resultset = Cassandra_Java.executeQuery(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def store_prices_list = Convert_ResultSet.convertCassandraResultSetToJson(store_prices_resultset)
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
    * def local_price_coupons_epc_lkp_rs = Cassandra_Java.executeQuery(cassandra_session, "delete from one_ppc_local_price_coupons_epc_lkp where facility_id = '" + facility_id + "' and item_id = '" + upc + "';")
    * def local_price_coupons_epc_lkp_rs = Cassandra_Java.executeQuery(cassandra_session, "delete from one_ppc_local_price_coupons_lkp where facility_id = '" + facility_id + "' and coupon_id = '" + linked_offer_cd + "' and effective_date > '" + effective_date_minus_day + "' and effective_date < '" + effective_date_plus_day + "';")
    * def local_price_coupons_epc_lkp_rs = Cassandra_Java.executeQuery(cassandra_session, "delete from one_ppc_local_price_linked_offer_details_lkp where division_id = '" + division + "' and linked_offer_cd = '" + linked_offer_cd + "';")

  @smoke @regression
  Scenario: upsert_price_info event flow for item linked to MUST BUY promo
    * def upsert_price_info_payload =
      """
      {
        "eventHeader": {
          "id": "e2064e98-2ad1-4638-9db3-23a8e84d97c6",
          "time": 1722372933562,
          "type": "UPSERT_PRICE_INFO",
          "source": "POSH"
        },
        "upc": "0007800001640",
        "division": "018",
        "store": "00038",
        "effDate": "08/21/2024",
        "orderBy": null,
        "sellBy": "Unit",
        "loyaltyFlag": "L",
        "labelCode": "WQTY",
        "regularPrice": "2.49",
        "regularNFor": "01",
        "promoPrice": "4.0",
        "promoNFor": 2,
        "promoEffectiveDate": "06/26/2024",
        "promoExpirationDate": "02/05/2030",
        "maxCpnQty": 99,
        "cpnNo": "0010000000005",
        "untFtrAm": 20,
        "untPrcSizeCd": "W",
        "untOvdCd": "W",
        "easCd": null,
        "wicFl": "N",
        "depPluNo": "9740",
        "detLoyWgtCd": "N",
        "prcReqFl": "N",
        "itmReqFl": "N",
        "newTareCd": "0",
        "rstSlsCd": "00",
        "fsaFl": "N",
        "referencePriceAmt": "0.0",
        "upcType": "BASE"
      }
      """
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
    * def dlt_facility_id_xref_rs = Cassandra_Java.executeQuery(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_list = Convert_ResultSet.convertCassandraResultSetToJson(dlt_facility_id_xref_rs)
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})
    * def local_price_coupons_epc_lkp_rs = Cassandra_Java.executeQuery(cassandra_session, "delete from one_ppc_local_price_coupons_epc_lkp where facility_id = '" + facility_id + "' and item_id = '" + upc + "';")
    * def local_price_coupons_epc_lkp_rs = Cassandra_Java.executeQuery(cassandra_session, "delete from one_ppc_local_price_coupons_lkp where facility_id = '" + facility_id + "' and coupon_id = '" + linked_offer_cd + "' and effective_date > '" + effective_date_minus_day + "' and effective_date < '" + effective_date_plus_day + "';")
    * def local_price_coupons_epc_lkp_rs = Cassandra_Java.executeQuery(cassandra_session, "delete from one_ppc_local_price_linked_offer_details_lkp where division_id = '" + division + "' and linked_offer_cd = '" + linked_offer_cd + "';")

    #Produce upsert_price_info in desp
    * karate.call('upsert-price-info.feature', upsert_price_info_payload)

    #Validate store_prices record in table
    * testUtility.sleep(1)
    * def store_prices_resultset = Cassandra_Java.executeQuery(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def store_prices_list = Convert_ResultSet.convertCassandraResultSetToJson(store_prices_resultset)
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
    * def local_price_coupons_epc_lkp_rs = Cassandra_Java.executeQuery(cassandra_session, "delete from one_ppc_local_price_coupons_epc_lkp where facility_id = '" + facility_id + "' and item_id = '" + upc + "';")
    * def local_price_coupons_epc_lkp_rs = Cassandra_Java.executeQuery(cassandra_session, "delete from one_ppc_local_price_coupons_lkp where facility_id = '" + facility_id + "' and coupon_id = '" + linked_offer_cd + "' and effective_date > '" + effective_date_minus_day + "' and effective_date < '" + effective_date_plus_day + "';")
    * def local_price_coupons_epc_lkp_rs = Cassandra_Java.executeQuery(cassandra_session, "delete from one_ppc_local_price_linked_offer_details_lkp where division_id = '" + division + "' and linked_offer_cd = '" + linked_offer_cd + "';")

  @smoke @regression
  Scenario Outline: Validate that the Azure POSH consumer overwrites record when a request is sent for the same item and effective date
    * def upsert_price_info_payload =
      """
      {
        "eventHeader": {
          "id": "75a42326-5732-4a87-b868-93b7fee2fa94",
          "time": 1725598336616,
          "type": "UPSERT_PRICE_INFO",
          "source": "POSH"
        },
        "upc": "0073468949241",
        "division": "014",
        "store": "00383",
        "effDate": "08/31/2024",
        "orderBy": "Unit",
        "sellBy": "Unit",
        "loyaltyFlag": "L",
        "labelCode": "PFS1",
        "regularPrice": "24.99",
        "regularNFor": "01",
        "promoPrice": "12.49",
        "promoNFor": 1,
        "promoEffectiveDate": "08/31/2024",
        "promoExpirationDate": "09/12/2024",
        "maxCpnQty": 99,
        "cpnNo": "0010000011689",
        "untFtrAm": 1.0,
        "untPrcSizeCd": "D",
        "untOvdCd": "D",
        "easCd": null,
        "wicFl": "N",
        "depPluNo": "0000",
        "detLoyWgtCd": "N",
        "prcReqFl": "N",
        "itmReqFl": "N",
        "newTareCd": "0",
        "rstSlsCd": "00",
        "fsaFl": "N",
        "referencePriceAmt": "0.0",
        "referenceNFor": null,
        "upcType": "BASE"
      }
      """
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
    * def dlt_facility_id_xref_rs = Cassandra_Java.executeQuery(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_list = Convert_ResultSet.convertCassandraResultSetToJson(dlt_facility_id_xref_rs)
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})
    * def local_price_coupons_epc_lkp_rs = Cassandra_Java.executeQuery(cassandra_session, "delete from one_ppc_local_price_coupons_epc_lkp where facility_id = '" + facility_id + "' and item_id = '" + upc + "';")
    * def local_price_coupons_epc_lkp_rs = Cassandra_Java.executeQuery(cassandra_session, "delete from one_ppc_local_price_coupons_lkp where facility_id = '" + facility_id + "' and coupon_id = '" + linked_offer_cd + "' and effective_date > '" + effective_date_minus_day + "' and effective_date < '" + effective_date_plus_day + "';")
    * def local_price_coupons_epc_lkp_rs = Cassandra_Java.executeQuery(cassandra_session, "delete from one_ppc_local_price_linked_offer_details_lkp where division_id = '" + division + "' and linked_offer_cd = '" + linked_offer_cd + "';")

    #Produce upsert_price_info in desp
    * karate.call('<api-event-call>', upsert_price_info_payload)

    #Validate store_prices record in table
    * testUtility.sleep(2)
    * def store_prices_resultset = Cassandra_Java.executeQuery(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def store_prices_list = Convert_ResultSet.convertCassandraResultSetToJson(store_prices_resultset)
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
    And match store_prices_row.fee_links_cd == "<fee_links_cd>"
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
    And match store_prices_row.reference_nfor_cnt =="null"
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

    * def overwrite_upsert_price_info_payload =
      """
      {
        "eventHeader": {
          "id": "75a42326-5732-4a87-b868-93b7fee2fa94",
          "time": 1725598336616,
          "type": "UPSERT_PRICE_INFO",
          "source": "POSH"
        },
        "upc": "0073468949241",
        "division": "014",
        "store": "00383",
        "effDate": "08/31/2024",
        "orderBy": "Unit",
        "sellBy": "Unit",
        "loyaltyFlag": "L",
        "labelCode": "PFS1",
        "regularPrice": "30.99",
        "regularNFor": "01",
        "promoPrice": "15.49",
        "promoNFor": 1,
        "promoEffectiveDate": "08/31/2024",
        "promoExpirationDate": "09/19/2024",
        "maxCpnQty": 99,
        "cpnNo": "0010000011689",
        "untFtrAm": 1.0,
        "untPrcSizeCd": "D",
        "untOvdCd": "D",
        "easCd": null,
        "wicFl": "N",
        "depPluNo": "0000",
        "detLoyWgtCd": "N",
        "prcReqFl": "N",
        "itmReqFl": "N",
        "newTareCd": "0",
        "rstSlsCd": "00",
        "fsaFl": "N",
        "referencePriceAmt": "0.0",
        "referenceNFor": null,
        "upcType": "BASE"
      }
      """
    * def overwritten_expiration_date = parser.parseDate(overwrite_upsert_price_info_payload.promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Produce upsert_price_info in desp
    * karate.call('<api-event-call>',  overwrite_upsert_price_info_payload)

    #Validate store_prices record in table
    * testUtility.sleep(2)
    * def store_prices_resultset = Cassandra_Java.executeQuery(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def store_prices_list = Convert_ResultSet.convertCassandraResultSetToJson(store_prices_resultset)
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
    And match store_prices_row.fee_links_cd == "<fee_links_cd>"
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
    * def local_price_coupons_epc_lkp_rs = Cassandra_Java.executeQuery(cassandra_session, "delete from one_ppc_local_price_coupons_epc_lkp where facility_id = '" + facility_id + "' and item_id = '" + upc + "';")
    * def local_price_coupons_epc_lkp_rs = Cassandra_Java.executeQuery(cassandra_session, "delete from one_ppc_local_price_coupons_lkp where facility_id = '" + facility_id + "' and coupon_id = '" + linked_offer_cd + "' and effective_date > '" + effective_date_minus_day + "' and effective_date < '" + effective_date_plus_day + "';")
    * def local_price_coupons_epc_lkp_rs = Cassandra_Java.executeQuery(cassandra_session, "delete from one_ppc_local_price_linked_offer_details_lkp where division_id = '" + division + "' and linked_offer_cd = '" + linked_offer_cd + "';")

    Examples:
      | api-event-call                        | type-of-event                   | fsa_flg | fee_links_cd |
      | upsert-price-info.feature             | STORE_PRICE_UPDATE_EVENT        | N       | 0000         |
      | upsert-ace-immediate-event.feature    | STORE_PRICE_ACE_IMMEDIATE_EVENT | N       | null         |
      | upsert-full-load-event.feature        | STORE_PRICE_FULL_LOAD_EVENT     | null    | 0000         |

  @smoke @regression
  Scenario Outline: Validate that the Azure POSH consumer DOES NOT overwrite records with requests that are sent for same item but different effective date
    * def upsert_price_info_payload =
      """
      {
        "eventHeader": {
          "id": "75a42326-5732-4a87-b868-93b7fee2fa94",
          "time": 1725598336616,
          "type": "UPSERT_PRICE_INFO",
          "source": "POSH"
        },
        "upc": "0073468949242",
        "division": "014",
        "store": "00383",
        "effDate": "08/31/2024",
        "orderBy": "Unit",
        "sellBy": "Unit",
        "loyaltyFlag": "L",
        "labelCode": "PFS1",
        "regularPrice": "30.99",
        "regularNFor": "01",
        "promoPrice": "15.49",
        "promoNFor": 1,
        "promoEffectiveDate": "08/31/2024",
        "promoExpirationDate": "09/19/2024",
        "maxCpnQty": 99,
        "cpnNo": "0010000011689",
        "untFtrAm": 1.0,
        "untPrcSizeCd": "D",
        "untOvdCd": "D",
        "easCd": null,
        "wicFl": "N",
        "depPluNo": "0000",
        "detLoyWgtCd": "N",
        "prcReqFl": "N",
        "itmReqFl": "N",
        "newTareCd": "0",
        "rstSlsCd": "00",
        "fsaFl": "N",
        "referencePriceAmt": "0.0",
        "referenceNFor": null,
        "upcType": "BASE"
      }
      """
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
    * def dlt_facility_id_xref_rs = Cassandra_Java.executeQuery(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_list = Convert_ResultSet.convertCassandraResultSetToJson(dlt_facility_id_xref_rs)
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})
    * def local_price_coupons_epc_lkp_rs = Cassandra_Java.executeQuery(cassandra_session, "delete from one_ppc_local_price_coupons_epc_lkp where facility_id = '" + facility_id + "' and item_id = '" + upc + "';")
    * def local_price_coupons_epc_lkp_rs = Cassandra_Java.executeQuery(cassandra_session, "delete from one_ppc_local_price_coupons_lkp where facility_id = '" + facility_id + "' and coupon_id = '" + linked_offer_cd + "' and effective_date > '" + effective_date_minus_day + "' and effective_date < '" + effective_date_plus_day + "';")
    * def local_price_coupons_epc_lkp_rs = Cassandra_Java.executeQuery(cassandra_session, "delete from one_ppc_local_price_linked_offer_details_lkp where division_id = '" + division + "' and linked_offer_cd = '" + linked_offer_cd + "';")

    #Produce upsert_price_info in desp
    * karate.call('<api-event-call>', upsert_price_info_payload)

    #Validate store_prices record in table
    * testUtility.sleep(2)
    * def store_prices_resultset = Cassandra_Java.executeQuery(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def store_prices_list = Convert_ResultSet.convertCassandraResultSetToJson(store_prices_resultset)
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
    And match store_prices_row.fee_links_cd == "<fee_links_cd>"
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
    And match store_prices_row.unit_of_measure == "EA"
    And match store_prices_row.unit_per_cd == "D"
    And match store_prices_row.unit_size_cd == "D"
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == "N"

    * def overwrite_upsert_price_info_payload =
      """
      {
        "eventHeader": {
          "id": "75a42326-5732-4a87-b868-93b7fee2fa94",
          "time": 1725598336616,
          "type": "UPSERT_PRICE_INFO",
          "source": "POSH"
        },
        "upc": "0073468949242",
        "division": "014",
        "store": "00383",
        "effDate": "08/31/2022",
        "orderBy": "Unit",
        "sellBy": "Unit",
        "loyaltyFlag": "L",
        "labelCode": "PFS1",
        "regularPrice": "14.99",
        "regularNFor": "01",
        "promoPrice": "7.49",
        "promoNFor": 1,
        "promoEffectiveDate": "08/31/2024",
        "promoExpirationDate": "09/19/2024",
        "maxCpnQty": 99,
        "cpnNo": "0010000011689",
        "untFtrAm": 1.0,
        "untPrcSizeCd": "D",
        "untOvdCd": "D",
        "easCd": null,
        "wicFl": "N",
        "depPluNo": "0000",
        "detLoyWgtCd": "N",
        "prcReqFl": "N",
        "itmReqFl": "N",
        "newTareCd": "0",
        "rstSlsCd": "00",
        "fsaFl": "N",
        "referencePriceAmt": "0.0",
        "referenceNFor": null,
        "upcType": "BASE"
      }
      """

    #Produce upsert_price_info in desp
    * karate.call('<api-event-call>',  overwrite_upsert_price_info_payload)

    #Validate store_prices record in table
    * testUtility.sleep(2)
    * def store_prices_resultset = Cassandra_Java.executeQuery(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def store_prices_list = Convert_ResultSet.convertCassandraResultSetToJson(store_prices_resultset)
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
    And match store_prices_row.fee_links_cd == "<fee_links_cd>"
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
    And match store_prices_row.unit_of_measure == "EA"
    And match store_prices_row.unit_per_cd == "D"
    And match store_prices_row.unit_size_cd == "D"
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == "N"

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})
    * def local_price_coupons_epc_lkp_rs = Cassandra_Java.executeQuery(cassandra_session, "delete from one_ppc_local_price_coupons_epc_lkp where facility_id = '" + facility_id + "' and item_id = '" + upc + "';")
    * def local_price_coupons_epc_lkp_rs = Cassandra_Java.executeQuery(cassandra_session, "delete from one_ppc_local_price_coupons_lkp where facility_id = '" + facility_id + "' and coupon_id = '" + linked_offer_cd + "' and effective_date > '" + effective_date_minus_day + "' and effective_date < '" + effective_date_plus_day + "';")
    * def local_price_coupons_epc_lkp_rs = Cassandra_Java.executeQuery(cassandra_session, "delete from one_ppc_local_price_linked_offer_details_lkp where division_id = '" + division + "' and linked_offer_cd = '" + linked_offer_cd + "';")

    Examples:
      | api-event-call                        | type-of-event                   | fsa_flg | fee_links_cd |
      | upsert-price-info.feature             | STORE_PRICE_UPDATE_EVENT        | N       | 0000         |
      | upsert-ace-immediate-event.feature    | STORE_PRICE_ACE_IMMEDIATE_EVENT | N       | null         |
      | upsert-full-load-event.feature        | STORE_PRICE_FULL_LOAD_EVENT     | null    | 0000         |