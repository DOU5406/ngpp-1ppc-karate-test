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

  @select_dlt_facility_id_xref
  Scenario: get record from one_ppc_dlt_facility_id_xref table
    # get record from one_ppc_store_prices table with division and store
    Given def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    When def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    And def facility_id = dlt_facility_id_xref_row.facility_id