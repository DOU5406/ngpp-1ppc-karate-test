Feature: Cassandra database utility

  Background:
    * def cassandra_utility = Java.type('com.krogerqa.oneppc.utils.CassandraUtility')
    * def cassandra_session = cassandra_utility.getCassandraSession( cassandra_db_host, 9042, cassandra_db_name,  cassandra_db_user,  cassandra_db_password )

  @select_store_prices
  Scenario: get record from one_ppc_store_prices table
    # get record from one_ppc_store_prices table with facility_id, item_id and effective_date
    Given def store_prices_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + item_id + "' ALLOW FILTERING;")
    When json store_prices_row = karate.filter(karate.eval(store_prices_list), row => row.effective_date == effective_date)[0]
    And karate.log(store_prices_row)

  @delete_store_prices
  Scenario: delete record from one_ppc_store_prices table
    # delete record from one_ppc_store_prices table with facility_id and item_id
    Given cassandra_utility.query(cassandra_session, "delete from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + item_id + "';")

  @select_store_prices_w_epc_event
  Scenario: get record from one_ppc_store_prices table
    # get record from one_ppc_store_prices table with facility_id, item_id and effective_date
    Given def store_prices_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + item_id + "' and event_type_cd = '" + event + "' ALLOW FILTERING;")
    When json store_prices_row = karate.filter(karate.eval(store_prices_list), row => row.effective_date == effective_date)[0]
    And karate.log(store_prices_row)

  @select_store_prices_w_event_and_epc_type
  Scenario: get record from one_ppc_store_prices table
    # get record from one_ppc_store_prices table with facility_id, item_id, event_type_cd, epc_type_txt and effective_date
    Given def store_prices_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + item_id + "' and event_type_cd = '" + event + "' and epc_type_txt = '" + epc_type_txt + "' ALLOW FILTERING;")
    When json store_prices_row = karate.filter(karate.eval(store_prices_list), row => row.effective_date == effective_date)[0]
    And karate.log(store_prices_row)

  @select_exist_store_price
  Scenario: get records count from one_ppc_store_prices table
    # get record count from one_ppc_store_prices table with facility_id and item_id
    Given def store_prices_list = cassandra_utility.query(cassandra_session, "select count(*) from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + item_id + "' and event_type_cd = '" + event + "' ALLOW FILTERING;")
    And def row = get[0] store_prices_list[0:]
    * def exist = row.count >= 1
    And match exist == true

  @select_epc_not_applied
  Scenario: get records count from one_ppc_store_prices table
  # get record count from one_ppc_store_prices table with facility_id and item_id
    Given def store_prices_list = cassandra_utility.query(cassandra_session, "select count(*) from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + item_id + "' and event_type_cd = '" + event + "' ALLOW FILTERING;")
    And def row = get[0] store_prices_list[0:]
    * def exist = row.count >= 1
    And match exist == false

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
    # get record from one_ppc_dlt_facility_id_xref table with division and store
    Given def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    When def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    And def facility_id = dlt_facility_id_xref_row.facility_id

  @select_dlt_facility_id_xref_row
  Scenario: get complete row from one_ppc_dlt_facility_id_xref table
    # get record from one_ppc_dlt_facility_id_xref table with division_id, store_id, and facility_id
    Given def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "' and facility_id = '" + facility + "'ALLOW FILTERING;")
    When def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    And karate.log(dlt_facility_id_xref_row)

  @delete_dlt_facility_id_xref
  Scenario: delete records from one_ppc_dlt_facility_id_xref table
    # delete record from one_ppc_dlt_facility_id_xref table with division_id and store_id
    Given cassandra_utility.query(cassandra_session, "delete from one_ppc_dlt_facility_id_xref where division_id = '" + division_id + "' and store_id = '" + store_id + "';")

  @delete_local_price_coupons_epc_lkp
  Scenario: delete record from one_ppc_local_price_coupons_epc_lkp table
    # delete record from one_ppc_local_price_coupons_epc_lkp table with division and store
    Given cassandra_utility.executeQuery(cassandra_session, "delete from one_ppc_local_price_coupons_epc_lkp where facility_id = '" + facility_id + "' and item_id = '" + upc + "';")

  @select_local_price_linked_offer_details_lkp
  Scenario: select record from one_ppc_local_price_linked_offer_details_lkp table
    # select record from one_ppc_local_price_linked_offer_details_lkp table with division and linked_offer_cd
    Given def linked_offer_details_lkp_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_local_price_linked_offer_details_lkp where division_id = '" + division + "' and linked_offer_cd = '" + linked_offer_cd + "';")
    And def linked_offer_details_lkp_row = get[0] linked_offer_details_lkp_list[0:]
    And karate.log(linked_offer_details_lkp_row)

  @select_local_price_linked_offer_details_lkp_by_effective_ts
  Scenario: select record from one_ppc_local_price_linked_offer_details_lkp table
    # select record from one_ppc_local_price_linked_offer_details_lkp table with division, linked_offer_cd and effective_ts
    Given def linked_offer_details_lkp_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_local_price_linked_offer_details_lkp where division_id = '" + division + "' and linked_offer_cd = '" + linked_offer_cd + "';")
    And def linked_offer_details_lkp_row = karate.eval(linked_offer_details_lkp_list).filter(row => row.effective_ts == effective_ts)[0]
    And karate.log(linked_offer_details_lkp_row)

  @delete_local_price_linked_offer_details_lkp
  Scenario: delete record from one_ppc_local_price_coupons_epc_lkp table
    # delete record from one_ppc_local_price_coupons_epc_lkp table with division and linked_offer_cd
    * cassandra_utility.executeQuery(cassandra_session, "delete from one_ppc_local_price_linked_offer_details_lkp where division_id = '" + division + "' and linked_offer_cd = '" + linked_offer_cd + "';")

  @select_count_local_price_linked_offer_details_lkp
  Scenario: get records count from one_ppc_local_price_linked_offer_details_lkp table
    # get record count from one_ppc_local_price_linked_offer_details_lkp table with facility_id and item_id
    Given def deleted_linked_offer_list = cassandra_utility.query(cassandra_session, "select count(*) from one_ppc_local_price_linked_offer_details_lkp where linked_offer_cd = '" + linked_offer_cd + "' and division_id = '" + division + "' ALLOW FILTERING;")
    And def row = get[0] deleted_linked_offer_list[0:]
    And def count = row.count

  @select_exist_local_price_linked_offer_details_lkp
  Scenario: get records count from one_ppc_local_price_linked_offer_details_lkp table
    # get record count from one_ppc_local_price_linked_offer_details_lkp table with facility_id and item_id
    Given def deleted_linked_offer_list = cassandra_utility.query(cassandra_session, "select count(*) from one_ppc_local_price_linked_offer_details_lkp where linked_offer_cd = '" + linked_offer_cd + "' and division_id = '" + division + "' ALLOW FILTERING;")
    And def row = get[0] deleted_linked_offer_list[0:]
    * def exist = row.count >= 1
    And match exist == true

  @select_not_exist_local_price_linked_offer_details_lkp
  Scenario: get records count from one_ppc_local_price_linked_offer_details_lkp table
    # get record count from one_ppc_local_price_linked_offer_details_lkp table with facility_id and item_id
    Given def deleted_linked_offer_list = cassandra_utility.query(cassandra_session, "select count(*) from one_ppc_local_price_linked_offer_details_lkp where linked_offer_cd = '" + linked_offer_cd + "' and division_id = '" + division + "' ALLOW FILTERING;")
    And def row = get[0] deleted_linked_offer_list[0:]
    * def exist = row.count >= 1
    And match exist == false

  @select_unit_of_measure_from_item_attribute
  Scenario: get record from one_ppc_item_attributes table
    # get record from one_ppc_item_attributes table with item_id
    Given def item_attribute_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_item_attributes where division = 'CORP' and item_id = '" + item_id + "' ALLOW FILTERING;")
    And karate.log(item_attribute_list)
    When json item_attribute_row = karate.filter(karate.eval(item_attribute_list), row => row.item_id == item_id)
    And def unit_of_measure = item_attribute_list == null || item_attribute_list == '[]' ? 'null' : item_attribute_row[0].unit_of_measure

  @delete_item_attribute
  Scenario: delete record from one_ppc_item_attributes table
    # delete record from one_ppc_item_attributes table with item_id
    * cassandra_utility.query(cassandra_session, "delete from one_ppc_item_attributes where division = 'CORP' and item_id = '" + item_id + "';")

  @insert_item_attribute
  Scenario: insert record into one_ppc_item_attributes table from json
    # insert into one_ppc_item_attributes table from json
    * def fc_sell_by = json.fc_sell_by != null ? "'" + json.fc_sell_by + "'" : null
    * def fc_sell_by_override = json.fc_sell_by_override != null ? "'" + json.fc_sell_by_override + "'" : null
    * def gtin_14 = json.gtin_14 != null ? "'" + json.gtin_14 + "'" : null
    * def inactive_flag = json.inactive_flag != null ? "'" + json.inactive_flag + "'" : null
    * def order_by = json.order_by != null ? "'" + json.order_by + "'" : null
    * def sell_by = json.sell_by != null ? "'" + json.sell_by + "'" : null
    * def unit_of_measure = json.unit_of_measure != null ? "'" + json.unit_of_measure + "'" : null

    * def values = "'" + json.item_id + "', '" + json.division + "', " + json.average_weight_per_unit + ", " + fc_sell_by + ", " + fc_sell_by_override + ", " + gtin_14 + ", " + inactive_flag + ", '" + json.modified_ts + "', " + order_by + ", " + sell_by + ", " + unit_of_measure
    * def query = "insert into oneppc.one_ppc_item_attributes (item_id, division, average_weight_per_unit, fc_sell_by, fc_sell_by_override, gtin_14, inactive_flag, modified_ts, order_by, sell_by, unit_of_measure) values (" + values + ");"
    * cassandra_utility.executeQuery(cassandra_session, query)

  @update_item_attribute
  Scenario: update record from one_ppc_item_attributes table
    # get record from one_ppc_item_attributes table with item_id
    Given def item_attribute_list = cassandra_utility.query(cassandra_session, "update from one_ppc_item_attributes set order_by = '" + order_by + "', sell_by = '" + sell_by + "' where division = 'CORP' and item_id = '" + item_id + "' ALLOW FILTERING;")

  @select_regional_regular_reference_stage
  Scenario: get record from one_ppc_regional_regular_reference_stage table
    # get record from one_ppc_regional_regular_reference_stage table with cluster_code and item_id
    Given def regional_regular_reference_stage_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_regional_regular_reference_stage where cluster_code = '" + cluster_code + "' and item_id = '" + item_id + "' ALLOW FILTERING;")
    And def regional_regular_reference_stage_row = karate.eval(regional_regular_reference_stage_list).filter(row => row.regular_effective_ts == effective_date)[0]
    And karate.log(regional_regular_reference_stage_row)

  @select_regional_combined_prices
  Scenario: get record from one_ppc_regional_combined_prices table
    # get record from one_ppc_regional_combined_prices table with cluster_code and item_id
    Given def regional_combined_prices_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_regional_combined_prices where cluster_code = '" + cluster_code + "' and item_id = '" + item_id + "' ALLOW FILTERING;")
    And def regional_combined_prices_row = karate.eval(regional_combined_prices_list).filter(row => row.effective_ts == effective_date)[0]
    And karate.log(regional_combined_prices_row)

  @select_exist_regional_combined_prices
  Scenario: check record exist from one_ppc_regional_combined_prices table
    # get record from one_ppc_regional_combined_prices table with cluster_code and item_id
    Given def regional_combined_prices_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_regional_combined_prices where cluster_code = '" + cluster_code + "' and item_id = '" + item_id + "' ALLOW FILTERING;")
    And def regional_combined_prices_row = karate.eval(regional_combined_prices_list).filter(row => row.effective_ts == effective_date)[0]
    And def exist = karate.sizeOf(regional_combined_prices_row) >= 1
    And match exist == true

  @select_base_trailer_lkp_base_item
  Scenario: get record from one_ppc_base_trailer_lkp table
    # get record from one_ppc_base_trailer_lkp table based on the base_item_id
    Given def baseTrailerTable = cassandra_utility.query(cassandra_session, "select * from one_ppc_base_trailer_lkp where base_item_id = '"+ base_item_id + "'ALLOW FILTERING;")

  @insert_base_trailer_lkp
  Scenario: inserts record to one_ppc_base_trailer_lkp table
    # inserts record to one_ppc_base_trailer_lkp table with base_item_id and trailer_item_id
    * cassandra_utility.executeQuery(cassandra_session, "INSERT INTO one_ppc_base_trailer_lkp ( trailer_item_id, base_item_id, modified_ts ) VALUES ('"+ trailer_item_id +"','"+ base_item_id +"', toTimestamp(now()));")

  @delete_base_trailer_lkp
  Scenario: deletes record from one_ppc_base_trailer_lkp table
    # deletes record from one_ppc_base_trailer_lkp table based on its trailer_item_id.
    * cassandra_utility.executeQuery(cassandra_session, "delete from one_ppc_base_trailer_lkp where trailer_item_id = '"+ trailer_item_id +"';")