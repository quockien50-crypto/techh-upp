
package vn.edu.vhu.ltdd.detai1;

import android.content.ContentValues;
import android.content.Context;
import android.database.Cursor;
import android.database.sqlite.SQLiteDatabase;
import android.database.sqlite.SQLiteOpenHelper;

import org.json.JSONArray;

import java.util.ArrayList;

public class DataStore {

    public static class Record {
        public String[] values;

        public Record(String... values) {
            this.values = values;
        }
    }

    public static final ArrayList<Record> vehicles = new ArrayList<>();
    public static final ArrayList<Record> drivers = new ArrayList<>();
    public static final ArrayList<Record> maintenances = new ArrayList<>();
    public static final ArrayList<Record> fuels = new ArrayList<>();

    private static DatabaseHelper helper;
    private static boolean initialized = false;

    private static class DatabaseHelper extends SQLiteOpenHelper {

        DatabaseHelper(Context context) {
            super(context, "fleet_management.db", null, 1);
        }

        @Override
        public void onCreate(SQLiteDatabase db) {
            createTable(db, "vehicles");
            createTable(db, "drivers");
            createTable(db, "maintenances");
            createTable(db, "fuels");
        }

        private void createTable(SQLiteDatabase db, String table) {
            db.execSQL("CREATE TABLE " + table + " (" +
                    "id INTEGER PRIMARY KEY AUTOINCREMENT, " +
                    "data TEXT NOT NULL)");
        }

        @Override
        public void onUpgrade(SQLiteDatabase db, int oldVersion, int newVersion) {
        }
    }

    public static void init(Context context) {
        if (initialized) return;

        helper = new DatabaseHelper(context.getApplicationContext());

        load("vehicles", vehicles);
        load("drivers", drivers);
        load("maintenances", maintenances);
        load("fuels", fuels);

        if (vehicles.isEmpty()) {
            vehicles.add(new Record(
                    "XE001", "51A-12345", "Hyundai", "Xe tải",
                    "5", "2022", "120000",
                    "20/12/2026", "20/01/2027",
                    "20/03/2027", "Đang hoạt động"
            ));
            save("vehicles", vehicles);
        }

        if (drivers.isEmpty()) {
            drivers.add(new Record(
                    "TX001", "Nguyễn Văn An",
                    "0901234567", "B2"
            ));
            save("drivers", drivers);
        }

        if (maintenances.isEmpty()) {
            maintenances.add(new Record(
                    "BD001", "51A-12345", "15/11/2026",
                    "Thay dầu và kiểm tra phanh",
                    "1500000", "Gara ABC", "110000",
                    "Đã hoàn thành"
            ));
            save("maintenances", maintenances);
        }

        if (fuels.isEmpty()) {
            fuels.add(new Record(
                    "NL001", "51A-12345", "08/11/2026",
                    "60", "1500000", "110000"
            ));
            save("fuels", fuels);
        }

        initialized = true;
    }

    private static void load(String table, ArrayList<Record> list) {
        list.clear();

        SQLiteDatabase db = helper.getReadableDatabase();

        try (Cursor cursor = db.rawQuery(
                "SELECT data FROM " + table + " ORDER BY id",
                null)) {

            while (cursor.moveToNext()) {
                String json = cursor.getString(0);

                JSONArray array = new JSONArray(json);
                String[] values = new String[array.length()];

                for (int i = 0; i < array.length(); i++) {
                    values[i] = array.optString(i, "");
                }

                list.add(new Record(values));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    public static void save(String table, ArrayList<Record> list) {
        if (helper == null) return;

        SQLiteDatabase db = helper.getWritableDatabase();

        db.beginTransaction();

        try {
            db.delete(table, null, null);

            for (Record record : list) {
                JSONArray array = new JSONArray();

                for (String value : record.values) {
                    array.put(value);
                }

                ContentValues values = new ContentValues();
                values.put("data", array.toString());

                db.insert(table, null, values);
            }

            db.setTransactionSuccessful();

        } finally {
            db.endTransaction();
        }
    }
}
