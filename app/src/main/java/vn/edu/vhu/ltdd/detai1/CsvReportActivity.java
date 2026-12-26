
package vn.edu.vhu.ltdd.detai1;

import android.app.Activity;
import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;
import android.view.ViewGroup;
import android.widget.Button;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.widget.TextView;
import android.widget.Toast;

import androidx.appcompat.app.AppCompatActivity;

import java.io.OutputStream;
import java.io.OutputStreamWriter;
import java.nio.charset.StandardCharsets;
import java.util.Locale;

public class CsvReportActivity extends AppCompatActivity {

    private EditText edtBienSo;
    private TextView tvKetQua;

    private String csvContent = "";

    private double chiPhiNhienLieu = 0;
    private double chiPhiBaoDuong = 0;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);

        DataStore.init(this);

        LinearLayout layout = new LinearLayout(this);
        layout.setOrientation(LinearLayout.VERTICAL);
        layout.setPadding(32, 32, 32, 32);

        TextView title = new TextView(this);
        title.setText("BÁO CÁO CHI PHÍ THEO XE");
        title.setTextSize(22);
        title.setPadding(0, 0, 0, 24);
        layout.addView(title);

        edtBienSo = new EditText(this);
        edtBienSo.setHint("Nhập biển số xe");
        edtBienSo.setSingleLine(true);
        layout.addView(edtBienSo);

        Button btnTinh = new Button(this);
        btnTinh.setText("TÍNH CHI PHÍ");
        layout.addView(btnTinh);

        tvKetQua = new TextView(this);
        tvKetQua.setTextSize(17);
        tvKetQua.setPadding(0, 24, 0, 24);
        layout.addView(tvKetQua);

        Button btnXuat = new Button(this);
        btnXuat.setText("XUẤT FILE CSV");
        layout.addView(btnXuat);

        Button btnBack = new Button(this);
        btnBack.setText("QUAY LẠI");
        layout.addView(btnBack);

        setContentView(layout);

        btnTinh.setOnClickListener(v -> tinhChiPhi());

        btnXuat.setOnClickListener(v -> {
            if (csvContent.isEmpty()) {
                tinhChiPhi();
            }

            if (!csvContent.isEmpty()) {
                xuatCsv();
            }
        });

        btnBack.setOnClickListener(v -> finish());
    }

    private void tinhChiPhi() {

        String bienSo = edtBienSo.getText()
                .toString().trim();

        if (bienSo.isEmpty()) {
            edtBienSo.setError("Nhập biển số xe");
            return;
        }

        chiPhiNhienLieu = 0;
        chiPhiBaoDuong = 0;

        int soPhieuNhienLieu = 0;
        int soLanBaoDuong = 0;

        for (DataStore.Record r : DataStore.fuels) {

            if (r.values.length > 4
                    && r.values[1].equalsIgnoreCase(bienSo)) {

                try {
                    chiPhiNhienLieu += Double.parseDouble(
                            r.values[4].replace(",", "")
                    );

                    soPhieuNhienLieu++;

                } catch (Exception ignored) {
                }
            }
        }

        for (DataStore.Record r : DataStore.maintenances) {

            if (r.values.length > 4
                    && r.values[1].equalsIgnoreCase(bienSo)) {

                try {
                    chiPhiBaoDuong += Double.parseDouble(
                            r.values[4].replace(",", "")
                    );

                    soLanBaoDuong++;

                } catch (Exception ignored) {
                }
            }
        }

        double tongChiPhi =
                chiPhiNhienLieu + chiPhiBaoDuong;

        tvKetQua.setText(
                "Biển số: " + bienSo +
                        "\nSố phiếu nhiên liệu: " + soPhieuNhienLieu +
                        "\nChi phí nhiên liệu: " +
                        String.format(Locale.getDefault(), "%,.0f VNĐ",
                                chiPhiNhienLieu) +
                        "\nSố lần bảo dưỡng: " + soLanBaoDuong +
                        "\nChi phí bảo dưỡng: " +
                        String.format(Locale.getDefault(), "%,.0f VNĐ",
                                chiPhiBaoDuong) +
                        "\nTỔNG CHI PHÍ: " +
                        String.format(Locale.getDefault(), "%,.0f VNĐ",
                                tongChiPhi)
        );

        csvContent =
                "BienSo,SoPhieuNhienLieu,ChiPhiNhienLieu," +
                        "SoLanBaoDuong,ChiPhiBaoDuong,TongChiPhi\n" +

                        bienSo + "," +
                        soPhieuNhienLieu + "," +
                        chiPhiNhienLieu + "," +
                        soLanBaoDuong + "," +
                        chiPhiBaoDuong + "," +
                        tongChiPhi + "\n";
    }

    private void xuatCsv() {

        Intent intent = new Intent(
                Intent.ACTION_CREATE_DOCUMENT
        );

        intent.addCategory(
                Intent.CATEGORY_OPENABLE
        );

        intent.setType("text/csv");

        intent.putExtra(
                Intent.EXTRA_TITLE,
                "BaoCaoChiPhiXe.csv"
        );

        startActivityForResult(intent, 100);
    }

    @Override
    protected void onActivityResult(
            int requestCode,
            int resultCode,
            Intent data
    ) {
        super.onActivityResult(
                requestCode,
                resultCode,
                data
        );

        if (requestCode == 100
                && resultCode == Activity.RESULT_OK
                && data != null) {

            Uri uri = data.getData();

            try (OutputStream outputStream =
                         getContentResolver()
                                 .openOutputStream(uri);

                 OutputStreamWriter writer =
                         new OutputStreamWriter(
                                 outputStream,
                                 StandardCharsets.UTF_8
                         )) {

                // BOM giúp Excel đọc tiếng Việt
                writer.write("\uFEFF");

                writer.write(csvContent);

                writer.flush();

                Toast.makeText(
                        this,
                        "Xuất báo cáo CSV thành công",
                        Toast.LENGTH_LONG
                ).show();

            } catch (Exception e) {

                Toast.makeText(
                        this,
                        "Lỗi xuất CSV: " + e.getMessage(),
                        Toast.LENGTH_LONG
                ).show();
            }
        }
    }
}
