package com.krogerqa.oneppc.utils;

import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

import java.sql.ResultSet;
import java.sql.ResultSetMetaData;
import java.sql.SQLException;

public class SqlResultSetConverter {
        public SqlResultSetConverter() {
        }

        public static String convertSqlResultSetToJson(ResultSet rs) {
            JSONArray json = new JSONArray();

            try {
                ResultSetMetaData rsmd = rs.getMetaData();

                while(rs.next()) {
                    int numColumns = rsmd.getColumnCount();
                    JSONObject obj = new JSONObject();

                    for(int i = 1; i < numColumns + 1; ++i) {
                        String column_name = rsmd.getColumnName(i);
                        if (rsmd.getColumnType(i) == 2003) {
                            if (rs.getNString(column_name) != null) {
                                obj.put(column_name, rs.getArray(column_name));
                            } else {
                                obj.put(column_name, "null");
                            }
                        } else if (rsmd.getColumnType(i) == -5) {
                            if (rs.getInt(column_name) != 0) {
                                obj.put(column_name, rs.getInt(column_name));
                            } else {
                                obj.put(column_name, "null");
                            }
                        } else if (rsmd.getColumnType(i) == 16) {
                            if (!rs.wasNull()) {
                                obj.put(column_name, rs.getBoolean(column_name));
                            } else {
                                obj.put(column_name, "null");
                            }
                        } else if (rsmd.getColumnType(i) == 2004) {
                            if (rs.getBlob(column_name) != null) {
                                obj.put(column_name, rs.getBlob(column_name));
                            } else {
                                obj.put(column_name, "null");
                            }
                        } else if (rsmd.getColumnType(i) == 8) {
                            if (rs.getDouble(column_name) != 0.0) {
                                obj.put(column_name, rs.getDouble(column_name));
                            } else {
                                obj.put(column_name, "null");
                            }
                        } else if (rsmd.getColumnType(i) == 6) {
                            if (rs.getFloat(column_name) != 0.0F) {
                                obj.put(column_name, rs.getFloat(column_name));
                            } else {
                                obj.put(column_name, "null");
                            }
                        } else if (rsmd.getColumnType(i) == 4) {
                            if (rs.getInt(column_name) != 0) {
                                obj.put(column_name, rs.getInt(column_name));
                            } else {
                                obj.put(column_name, "null");
                            }
                        } else if (rsmd.getColumnType(i) == -9) {
                            if (rs.getNString(column_name) != null) {
                                obj.put(column_name, rs.getNString(column_name));
                            } else {
                                obj.put(column_name, "null");
                            }
                        } else if (rsmd.getColumnType(i) == 12) {
                            if (rs.getString(column_name) != null) {
                                obj.put(column_name, rs.getString(column_name));
                            } else {
                                obj.put(column_name, "null");
                            }
                        } else if (rsmd.getColumnType(i) == -6) {
                            if (rs.getInt(column_name) != 0) {
                                obj.put(column_name, rs.getInt(column_name));
                            } else {
                                obj.put(column_name, "null");
                            }
                        } else if (rsmd.getColumnType(i) == 5) {
                            if (rs.getInt(column_name) != 0) {
                                obj.put(column_name, rs.getInt(column_name));
                            } else {
                                obj.put(column_name, "null");
                            }
                        } else if (rsmd.getColumnType(i) == 91) {
                            if (rs.getDate(column_name) != null) {
                                obj.put(column_name, rs.getDate(column_name));
                            } else {
                                obj.put(column_name, "null");
                            }
                        } else if (rsmd.getColumnType(i) == 93) {
                            if (rs.getTimestamp(column_name) != null) {
                                obj.put(column_name, rs.getTimestamp(column_name));
                            } else {
                                obj.put(column_name, "null");
                            }
                        } else if (rsmd.getColumnType(i) == -155) {
                            if (rs.getTimestamp(column_name) != null) {
                                obj.put(column_name, rs.getTimestamp(column_name).toInstant());
                            } else {
                                obj.put(column_name, "null");
                            }
                        } else if (rsmd.getColumnType(i) == 2) {
                            if (rs.getBigDecimal(column_name) != null) {
                                obj.put(column_name, rs.getBigDecimal(column_name));
                            } else {
                                obj.put(column_name, "null");
                            }
                        } else if (rsmd.getColumnType(i) == -15) {
                            if (rs.getTimestamp(column_name) != null) {
                                obj.put(column_name, rs.getTimestamp(column_name));
                            } else {
                                obj.put(column_name, "null");
                            }
                        } else {
                            obj.put(column_name, rs.getObject(column_name));
                        }
                    }

                    json.put(obj);
                }
            } catch (SQLException var7) {
                var7.printStackTrace();
            } catch (JSONException var8) {
                JSONException e = var8;
                throw new RuntimeException(e);
            }

            return json.toString();
        }
}
