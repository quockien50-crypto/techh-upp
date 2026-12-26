
package vn.edu.vhu.ltdd.detai1;

import android.app.AlertDialog;
import android.os.Bundle;
import android.text.Editable;
import android.text.TextWatcher;
import android.view.View;
import android.widget.ArrayAdapter;
import android.widget.Button;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.widget.ListView;
import android.widget.TextView;
import android.widget.Toast;

import androidx.appcompat.app.AppCompatActivity;

import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.Locale;

public abstract class SimpleListActivity extends AppCompatActivity {

    protected abstract String getScreenTitle();

    protected abstract String[] getFieldNames();

    protected abstract ArrayList<DataStore.Record> getRecords();

    protected abstract String getAddButtonText();

    private final ArrayList<EditText> inputs = new ArrayList<>();
    private final ArrayList<String> visibleItems = new ArrayList<>();

    private ArrayAdapter<String> adapter;

    private EditText edtSearch;
    private ListView listView;
    private Button btnAdd;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);

        DataStore.init(this);

        setContentView(R.layout.activity_simple_list);

        TextView tvTitle = findViewById(R.id.tvScreenTitle);
        LinearLayout formContainer = findViewById(R.id.formContainer);

        edtSearch = findViewById(R.id.edtSearch);
        btnAdd = findViewById(R.id.btnAdd);

        Button btnBack = findViewById(R.id.btnBack);

        listView = findViewById(R.id.listViewRecords);

        tvTitle.setText(getScreenTitle());
        btnAdd.setText(getAddButtonText());

        createInputForm(formContainer);

        adapter = new ArrayAdapter<>(
                this,
                android.R.layout.simple_list_item_1,
                visibleItems
        );

        listView.setAdapter(adapter);

        refreshList("");

        btnAdd.setOnClickListener(v -> addRecord());

        btnBack.setOnClickListener(v -> finish());

        edtSearch.addTextChangedListener(new TextWatcher() {

            @Override
            public void beforeTextChanged(
                    CharSequence s,
                    int start,
                    int count,
                    int after
            ) {
            }

            @Override
            public void onTextChanged(
                    CharSequence s,
                    int start,
                    int before,
                    int count
            ) {
                refreshList(s.toString());
            }

            @Override
            public void afterTextChanged(Editable s) {
            }
        });

        listView.setOnItemClickListener(
                (parent, view, position, id) -> {

                    ArrayList<DataStore.Record> filtered =
                            getFilteredRecords(
                                    edtSearch.getText().toString()
                            );

                    if (position < filtered.size()) {
                        editRecord(filtered.get(position));
                    }
                }
        );

        listView.setOnItemLongClickListener(
                (parent, view, position, id) -> {

                    ArrayList<DataStore.Record> filtered =
                            getFilteredRecords(
                                    edtSearch.getText().toString()
                            );

                    if (position < filtered.size()) {
                        deleteRecord(filtered.get(position));
                    }

                    return true;
                }
        );
    }

    // =========================
    // TAO FORM NHAP DU LIEU
    // =========================

    private void createInputForm(LinearLayout container) {

        inputs.clear();

        String[] fields = getFieldNames();

        for (String field : fields) {

            EditText editText = new EditText(this);

            editText.setSingleLine(true);

            editText.setHint(field);

            editText.setPadding(20, 16, 20, 16);

            container.addView(editText);

            inputs.add(editText);
        }
    }

    // =========================
    // THEM DU LIEU
    // =========================

    private void addRecord() {

        String[] values = new String[inputs.size()];

        for (int i = 0; i < inputs.size(); i++) {

            values[i] = inputs.get(i)
                    .getText()
                    .toString()
                    .trim();

            if (values[i].isEmpty()) {

                inputs.get(i).setError(
                        "Vui lòng nhập thông tin"
                );

                inputs.get(i).requestFocus();

                return;
            }

            if (!validateField(
                    getFieldNames()[i],
                    values[i],
                    inputs.get(i)
            )) {
                return;
            }
        }

        if (!checkDuplicate(values, null)) {
            return;
        }

        DataStore.Record record =
                new DataStore.Record(values);

        getRecords().add(record);

        saveData();

        clearInputs();

        refreshList(edtSearch.getText().toString());

        Toast.makeText(
                this,
                "Đã thêm dữ liệu thành công",
                Toast.LENGTH_SHORT
        ).show();
    }

    // =========================
    // SUA DU LIEU
    // =========================

    private void editRecord(DataStore.Record record) {

        LinearLayout box = new LinearLayout(this);

        box.setOrientation(LinearLayout.VERTICAL);

        box.setPadding(24, 8, 24, 0);

        String[] names = getFieldNames();

        EditText[] editTexts = new EditText[names.length];

        for (int i = 0; i < names.length; i++) {

            EditText editText = new EditText(this);

            editText.setSingleLine(true);

            editText.setHint(names[i]);

            if (i < record.values.length) {
                editText.setText(record.values[i]);
            }

            box.addView(editText);

            editTexts[i] = editText;
        }

        AlertDialog dialog = new AlertDialog.Builder(this)
                .setTitle("Sửa thông tin")
                .setView(box)
                .setPositiveButton("Lưu", null)
                .setNegativeButton("Hủy", null)
                .create();

        dialog.setOnShowListener(d -> {

            Button btnSave = dialog.getButton(
                    AlertDialog.BUTTON_POSITIVE
            );

            btnSave.setOnClickListener(v -> {

                String[] newValues =
                        new String[editTexts.length];

                for (int i = 0; i < editTexts.length; i++) {

                    newValues[i] = editTexts[i]
                            .getText()
                            .toString()
                            .trim();

                    if (newValues[i].isEmpty()) {

                        editTexts[i].setError(
                                "Vui lòng nhập thông tin"
                        );

                        editTexts[i].requestFocus();

                        return;
                    }

                    if (!validateField(
                            names[i],
                            newValues[i],
                            editTexts[i]
                    )) {
                        return;
                    }
                }

                if (!checkDuplicate(newValues, record)) {
                    return;
                }

                record.values = newValues;

                saveData();

                refreshList(
                        edtSearch.getText().toString()
                );

                Toast.makeText(
                        this,
                        "Đã cập nhật dữ liệu",
                        Toast.LENGTH_SHORT
                ).show();

                dialog.dismiss();
            });
        });

        dialog.show();
    }

    // =========================
    // XOA DU LIEU
    // =========================

    private void deleteRecord(DataStore.Record record) {

        new AlertDialog.Builder(this)

                .setTitle("Xóa dữ liệu")

                .setMessage(
                        "Bạn có chắc muốn xóa mục này?"
                )

                .setPositiveButton("Xóa", (dialog, which) -> {

                    getRecords().remove(record);

                    saveData();

                    refreshList(
                            edtSearch.getText().toString()
                    );

                    Toast.makeText(
                            this,
                            "Đã xóa dữ liệu",
                            Toast.LENGTH_SHORT
                    ).show();
                })

                .setNegativeButton("Hủy", null)

                .show();
    }

    // =========================
    // KIEM TRA DU LIEU
    // =========================

    private boolean validateField(
            String field,
            String value,
            EditText input
    ) {

        String name = field.toLowerCase(
                Locale.ROOT
        );

        // KIEM TRA NGAY

        if (field.contains("dd/MM/yyyy")) {

            SimpleDateFormat format =
                    new SimpleDateFormat(
                            "dd/MM/yyyy",
                            Locale.getDefault()
                    );

            format.setLenient(false);

            try {

                Date date = format.parse(value);

                if (date == null) {
                    throw new ParseException(
                            "Ngày không hợp lệ",
                            0
                    );
                }

            } catch (ParseException e) {

                input.setError(
                        "Ngày phải có dạng dd/MM/yyyy"
                );

                input.requestFocus();

                return false;
            }
        }

        // KIEM TRA SO

        if (name.contains("tải trọng")
                || name.contains("năm sản xuất")
                || name.contains("số km")
                || name.contains("chi phí")
                || name.contains("số tiền")
                || name.contains("số lít")
                || name.contains("km đầu")
                || name.contains("km cuối")) {

            try {

                double number = Double.parseDouble(value);

                if (number < 0) {

                    input.setError(
                            "Giá trị không được âm"
                    );

                    input.requestFocus();

                    return false;
                }

                if (name.contains("năm sản xuất")
                        && (number < 1900
                        || number > 2100)) {

                    input.setError(
                            "Năm sản xuất không hợp lệ"
                    );

                    input.requestFocus();

                    return false;
                }

            } catch (NumberFormatException e) {

                input.setError(
                        "Vui lòng nhập số hợp lệ"
                );

                input.requestFocus();

                return false;
            }
        }

        return true;
    }

    // =========================
    // KIEM TRA TRUNG DU LIEU
    // =========================

    private boolean checkDuplicate(
            String[] values,
            DataStore.Record current
    ) {

        // Danh sach xe:
        // Kiem tra trung bien so

        if (getRecords() == DataStore.vehicles
                && values.length > 1) {

            String plate = values[1].trim();

            for (DataStore.Record record : getRecords()) {

                if (record == current) {
                    continue;
                }

                if (record.values.length > 1
                        && record.values[1]
                        .equalsIgnoreCase(plate)) {

                    Toast.makeText(
                            this,
                            "Biển số xe đã tồn tại",
                            Toast.LENGTH_SHORT
                    ).show();

                    return false;
                }
            }
        }

        return true;
    }

    // =========================
    // LUU SQLITE
    // =========================

    private void saveData() {

        String table;

        if (getRecords() == DataStore.vehicles) {
            table = "vehicles";

        } else if (getRecords() == DataStore.drivers) {
            table = "drivers";

        } else if (getRecords() == DataStore.maintenances) {
            table = "maintenances";

        } else if (getRecords() == DataStore.fuels) {
            table = "fuels";

        } else {
            return;
        }

        DataStore.save(
                table,
                getRecords()
        );
    }

    // =========================
    // TIM KIEM
    // =========================

    private ArrayList<DataStore.Record> getFilteredRecords(
            String query
    ) {

        ArrayList<DataStore.Record> result =
                new ArrayList<>();

        String keyword = query.toLowerCase(
                Locale.ROOT
        );

        for (DataStore.Record record : getRecords()) {

            StringBuilder text = new StringBuilder();

            for (String value : record.values) {

                text.append(value)
                        .append(" ");
            }

            if (text.toString()
                    .toLowerCase(Locale.ROOT)
                    .contains(keyword)) {

                result.add(record);
            }
        }

        return result;
    }

    // =========================
    // CAP NHAT DANH SACH
    // =========================

    private void refreshList(String queryText) {

        visibleItems.clear();

        ArrayList<DataStore.Record> filtered =
                getFilteredRecords(queryText);

        for (DataStore.Record record : filtered) {

            StringBuilder row = new StringBuilder();

            for (int i = 0; i < record.values.length; i++) {

                if (i > 0) {
                    row.append(" | ");
                }

                row.append(record.values[i]);
            }

            visibleItems.add(row.toString());
        }

        if (adapter != null) {
            adapter.notifyDataSetChanged();
        }
    }

    // =========================
    // XOA FORM NHAP
    // =========================

    private void clearInputs() {

        for (EditText input : inputs) {

            input.setText("");

            input.setError(null);
        }
    }
}
