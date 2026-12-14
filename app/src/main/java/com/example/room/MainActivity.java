package com.example.room;

import android.net.Uri;
import android.os.Bundle;
import android.util.Log;
import android.widget.Button;
import android.widget.EditText;
import android.widget.TextView;
import android.widget.Toast;

import androidx.activity.result.ActivityResultLauncher;
import androidx.activity.result.contract.ActivityResultContracts;
import androidx.appcompat.app.AppCompatActivity;

import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.util.List;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

public class MainActivity extends AppCompatActivity {

    private EditText etId, etNombre, etEdad;
    private TextView tvResultado, tvRutaArchivo;
    private UserDao userDao;
    private ExecutorService executor;
    private String rutaArchivoSeleccionado = "";

    private ActivityResultLauncher<String> filePickerLauncher;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_main);

        etId = findViewById(R.id.etId);
        etNombre = findViewById(R.id.etNombre);
        etEdad = findViewById(R.id.etEdad);
        tvResultado = findViewById(R.id.tvResultado);
        tvRutaArchivo = findViewById(R.id.tvRutaArchivo);

        Button btnSeleccionarArchivo = findViewById(R.id.btnSeleccionarArchivo);
        Button btnInsertar = findViewById(R.id.btnInsertar);
        Button btnActualizar = findViewById(R.id.btnActualizar);
        Button btnEliminar = findViewById(R.id.btnEliminar);
        Button btnActualizarLista = findViewById(R.id.btnActualizarLista);

        AppDatabase db = AppDatabase.getDatabase(this);
        userDao = db.userDao();

        executor = Executors.newSingleThreadExecutor();

        // Configurar selector de archivos
        filePickerLauncher = registerForActivityResult(
                new ActivityResultContracts.GetContent(),
                uri -> {
                    if (uri != null) {
                        String savedPath = copiarArchivoAAlmacenamientoInterno(uri);
                        if (savedPath != null) {
                            rutaArchivoSeleccionado = savedPath;
                            tvRutaArchivo.setText("Ruta: " + rutaArchivoSeleccionado);
                            Toast.makeText(this, "Archivo guardado en almacenamiento interno", Toast.LENGTH_SHORT).show();
                        } else {
                            Toast.makeText(this, "Error al guardar el archivo", Toast.LENGTH_SHORT).show();
                        }
                    }
                }
        );

        btnSeleccionarArchivo.setOnClickListener(v -> filePickerLauncher.launch("*/*"));
        btnInsertar.setOnClickListener(v -> insertarUsuario());
        btnActualizar.setOnClickListener(v -> actualizarUsuario());
        btnEliminar.setOnClickListener(v -> eliminarUsuario());
        btnActualizarLista.setOnClickListener(v -> mostrarUsuarios());

        mostrarUsuarios();
    }

    private String copiarArchivoAAlmacenamientoInterno(Uri uri) {
        try {
            InputStream inputStream = getContentResolver().openInputStream(uri);
            if (inputStream == null) return null;

            File myDir = new File(getFilesDir(), "archivos_usuarios");
            if (!myDir.exists()) {
                myDir.mkdirs();
            }

            String fileName = "archivo_" + System.currentTimeMillis();
            File destinationFile = new File(myDir, fileName);

            OutputStream outputStream = new FileOutputStream(destinationFile);
            byte[] buffer = new byte[1024];
            int length;
            while ((length = inputStream.read(buffer)) > 0) {
                outputStream.write(buffer, 0, length);
            }
            outputStream.close();
            inputStream.close();

            return destinationFile.getAbsolutePath();
        } catch (IOException e) {
            Log.e("RoomDemo", "Error copiando archivo", e);
            return null;
        }
    }

    private void insertarUsuario() {
        String nombre = etNombre.getText().toString().trim();
        String edadStr = etEdad.getText().toString().trim();

        if (nombre.isEmpty() || edadStr.isEmpty()) {
            Toast.makeText(this, "Completa nombre y edad", Toast.LENGTH_SHORT).show();
            return;
        }

        int edad;
        try {
            edad = Integer.parseInt(edadStr);
        } catch (NumberFormatException e) {
            Toast.makeText(this, "Edad inválida", Toast.LENGTH_SHORT).show();
            return;
        }

        User nuevo = new User(nombre, edad, rutaArchivoSeleccionado);

        executor.execute(() -> {
            userDao.insertUser(nuevo);
            Log.d("RoomDemo", "Usuario insertado con archivo: " + nombre);

            runOnUiThread(() -> {
                Toast.makeText(this, "Usuario insertado", Toast.LENGTH_SHORT).show();
                limpiarCampos();
                mostrarUsuarios();
            });
        });
    }

    private void actualizarUsuario() {
        String idStr = etId.getText().toString().trim();
        String nombre = etNombre.getText().toString().trim();
        String edadStr = etEdad.getText().toString().trim();

        if (idStr.isEmpty() || nombre.isEmpty() || edadStr.isEmpty()) {
            Toast.makeText(this, "Ingresa ID, nombre y edad para actualizar", Toast.LENGTH_SHORT).show();
            return;
        }

        int id, edad;
        try {
            id = Integer.parseInt(idStr);
            edad = Integer.parseInt(edadStr);
        } catch (NumberFormatException e) {
            Toast.makeText(this, "ID o Edad inválidos", Toast.LENGTH_SHORT).show();
            return;
        }

        User user = new User(nombre, edad, rutaArchivoSeleccionado);
        user.setId(id);

        executor.execute(() -> {
            userDao.updateUser(user);
            Log.d("RoomDemo", "Usuario actualizado: ID " + id);

            runOnUiThread(() -> {
                Toast.makeText(this, "Usuario actualizado", Toast.LENGTH_SHORT).show();
                limpiarCampos();
                mostrarUsuarios();
            });
        });
    }

    private void eliminarUsuario() {
        String idStr = etId.getText().toString().trim();

        if (idStr.isEmpty()) {
            Toast.makeText(this, "Ingresa el ID del usuario a eliminar", Toast.LENGTH_SHORT).show();
            return;
        }

        int id;
        try {
            id = Integer.parseInt(idStr);
        } catch (NumberFormatException e) {
            Toast.makeText(this, "ID inválido", Toast.LENGTH_SHORT).show();
            return;
        }

        executor.execute(() -> {
            userDao.deleteUserById(id);
            Log.d("RoomDemo", "Usuario eliminado: ID " + id);

            runOnUiThread(() -> {
                Toast.makeText(this, "Usuario eliminado", Toast.LENGTH_SHORT).show();
                limpiarCampos();
                mostrarUsuarios();
            });
        });
    }

    private void mostrarUsuarios() {
        executor.execute(() -> {
            List<User> lista = userDao.getAllUsers();

            StringBuilder sb = new StringBuilder();
            if (lista.isEmpty()) {
                sb.append("Sin usuarios registrados");
            } else {
                for (User u : lista) {
                    sb.append("ID: ").append(u.getId())
                            .append("\nNombre: ").append(u.getNombre())
                            .append("\nEdad: ").append(u.getEdad()).append(" años")
                            .append("\nRuta Archivo: ").append(u.getArchivoPath() != null && !u.getArchivoPath().isEmpty() ? u.getArchivoPath() : "Ninguno")
                            .append("\n--------------------\n");
                }
            }

            String resultadoFinal = sb.toString();
            runOnUiThread(() -> {
                if (!resultadoFinal.equals(tvResultado.getText().toString())) {
                    tvResultado.setText(resultadoFinal);
                }
            });
        });
    }

    private void limpiarCampos() {
        etId.setText("");
        etNombre.setText("");
        etEdad.setText("");
        rutaArchivoSeleccionado = "";
        tvRutaArchivo.setText("Ruta: Ningún archivo seleccionado");
    }

    @Override
    protected void onDestroy() {
        super.onDestroy();
        if (executor != null) executor.shutdown();
    }
}
