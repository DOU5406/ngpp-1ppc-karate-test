//
// Source code recreated from a .class file by IntelliJ IDEA
// (powered by FernFlower decompiler)
//

package com.krogerqa.oneppc.utils;

import com.datastax.driver.core.ColumnDefinitions;
import com.datastax.driver.core.ResultSet;
import com.datastax.driver.core.Row;
import com.datastax.driver.core.DataType.Name;
import java.util.Iterator;
import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

public class CassandraResultSetConverter {
    public CassandraResultSetConverter() {
    }

    public static String convertCassandraResultSetToJson(ResultSet rs) throws JSONException {
        JSONArray json = new JSONArray();
        Iterator rowIterator = rs.iterator();

        while(rowIterator.hasNext()) {
            Row row = (Row)rowIterator.next();
            JSONObject obj = new JSONObject();
            Iterator columnIterator = row.getColumnDefinitions().iterator();

            while(columnIterator.hasNext()) {
                ColumnDefinitions.Definition column = (ColumnDefinitions.Definition)columnIterator.next();
                String columnName = column.getName();
                if (column.getType().getName() == Name.TIMEUUID) {
                    if (!row.isNull(columnName)) {
                        obj.put(columnName, row.getUUID(columnName));
                    } else {
                        obj.put(columnName, "null");
                    }
                } else if (column.getType().getName() == Name.VARCHAR) {
                    if (!row.isNull(columnName)) {
                        obj.put(columnName, row.getString(columnName));
                    } else {
                        obj.put(columnName, "null");
                    }
                } else if (column.getType().getName() == Name.BOOLEAN) {
                    if (!row.isNull(columnName)) {
                        obj.put(columnName, row.getBool(columnName));
                    } else {
                        obj.put(columnName, "null");
                    }
                } else if (column.getType().getName() == Name.TIMESTAMP) {
                    if (!row.isNull(columnName)) {
                        obj.put(columnName, row.getTimestamp(columnName).toInstant());
                    } else {
                        obj.put(columnName, "null");
                    }
                } else if (column.getType().getName() == Name.BIGINT) {
                    if (!row.isNull(columnName)) {
                        obj.put(columnName, row.getLong(columnName));
                    } else {
                        obj.put(columnName, "null");
                    }
                } else if (column.getType().getName() == Name.DOUBLE) {
                    if (!row.isNull(columnName)) {
                        obj.put(columnName, row.getDouble(columnName));
                    } else {
                        obj.put(columnName, "null");
                    }
                } else if (column.getType().getName() == Name.FLOAT) {
                    if (!row.isNull(columnName)) {
                        obj.put(columnName, row.getFloat(columnName));
                    } else {
                        obj.put(columnName, "null");
                    }
                } else if (column.getType().getName() == Name.INT) {
                    if (!row.isNull(columnName)) {
                        obj.put(columnName, row.getInt(columnName));
                    } else {
                        obj.put(columnName, "null");
                    }
                } else if (column.getType().getName() == Name.TINYINT) {
                    if (!row.isNull(columnName)) {
                        obj.put(columnName, row.getInt(columnName));
                    } else {
                        obj.put(columnName, "null");
                    }
                } else if (column.getType().getName() == Name.SMALLINT) {
                    if (!row.isNull(columnName)) {
                        obj.put(columnName, row.getInt(columnName));
                    } else {
                        obj.put(columnName, "null");
                    }
                } else if (column.getType().getName() == Name.DATE) {
                    if (!row.isNull(columnName)) {
                        obj.put(columnName, row.getDate(columnName));
                    } else {
                        obj.put(columnName, "null");
                    }
                } else if (column.getType().getName() == Name.DECIMAL) {
                    if (row.getDecimal(columnName) != null) {
                        obj.put(columnName, row.getDecimal(columnName));
                    } else {
                        obj.put(columnName, "null");
                    }
                } else {
                    obj.put(columnName, row.getObject(columnName));
                }
            }

            json.put(obj);
        }

        return json.toString();
    }
}
