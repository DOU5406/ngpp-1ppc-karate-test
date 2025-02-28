Feature: Cassandra database utility

  Background:
    * def cassandra_utility = Java.type('com.krogerqa.oneppc.utils.CassandraUtility')
    * def cassandra_session = cassandra_utility.getCassandraSession( cassandra_db_host, 9042, cassandra_db_name,  cassandra_db_user,  cassandra_db_password )
    * configure afterScenario =
      """
      function() {
        var msg = "Close DB Cassandra connection " + cassandra_session
        karate.log(msg)
        cassandra_utility.close()
      }
      """

  @select_store_prices
  Scenario: get record from one_ppc_store_prices table
    # get record from one_ppc_store_prices table with facility_id, item_id and effective_date
    Given def store_prices_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + item_id + "' ALLOW FILTERING;")
    When json store_prices_row = karate.filter(karate.eval(store_prices_list), row => row.effective_date == effective_date)[0]
    And karate.log(store_prices_row)

  @select_store_prices_wo_filter
  Scenario: get record from one_ppc_store_prices table
    # get record from one_ppc_store_prices table with facility_id, item_id and effective_date
    Given def store_prices_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + item_id + "' and effective_date = '" + effective_date + "' ALLOW FILTERING;")
    And karate.log(store_prices_list)

  @select_count_store_prices
  Scenario: get records count from one_ppc_store_prices table
    # get record count from one_ppc_store_prices table with facility_id and item_id
    Given def store_prices_list = cassandra_utility.query(cassandra_session, "select count(*) from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + item_id + "' ALLOW FILTERING;")
    And def row = get[0] store_prices_list[0:]
    And def count = row.count

  @select_dlt_facility_id_xref
  Scenario: get record from one_ppc_dlt_facility_id_xref table
    # get record from one_ppc_store_prices table with division and store
    Given def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    When def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    And def facility_id = dlt_facility_id_xref_row.facility_id

  @delete_local_price_coupons_epc_lkp
  Scenario: delete record from one_ppc_local_price_coupons_epc_lkp table
    # delete record from one_ppc_local_price_coupons_epc_lkp table with division and store
    Given cassandra_utility.executeQuery(cassandra_session, "delete from one_ppc_local_price_coupons_epc_lkp where facility_id = '" + facility_id + "' and item_id = '" + upc + "';")

  @delete_local_price_linked_offer_details_lkp
  Scenario: delete record from one_ppc_local_price_coupons_epc_lkp table
    # delete record from one_ppc_local_price_coupons_epc_lkp table with division and linked_offer_cd
    * cassandra_utility.executeQuery(cassandra_session, "delete from one_ppc_local_price_linked_offer_details_lkp where division_id = '" + division + "' and linked_offer_cd = '" + linked_offer_cd + "';")

  @select_unit_of_measure_from_item_attribute
  Scenario: get record from one_ppc_item_attributes table
    # get record from one_ppc_item_attributes table with item_id
    Given def item_attribute_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_item_attributes where division = 'CORP' and item_id = '" + item_id + "' ALLOW FILTERING;")
    And karate.log(item_attribute_list)
    When json item_attribute_row = karate.filter(karate.eval(item_attribute_list), row => row.item_id == item_id)
    And def unit_of_measure = item_attribute_list == null || item_attribute_list == '[]' ? 'null' : item_attribute_row[0].unit_of_measure