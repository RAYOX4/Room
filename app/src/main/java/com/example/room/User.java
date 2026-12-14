package com.example.room;

import androidx.room.Entity;
import androidx.room.Ignore;
import androidx.room.PrimaryKey;

@Entity(tableName = "usuarios")
public class User {
    @PrimaryKey(autoGenerate = true)
    private int id;
    private String nombre;
    private int edad;
    private String archivoPath;

    // Constructor principal que Room utilizará
    public User(String nombre, int edad, String archivoPath) {
        this.nombre = nombre;
        this.edad = edad;
        this.archivoPath = archivoPath;
    }

    // Constructor secundario (anotado con @Ignore para que Room no seconfunda)
    @Ignore
    public User(String nombre, int edad) {
        this.nombre = nombre;
        this.edad = edad;
        this.archivoPath = "";
    }

    // Getters y Setters
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getNombre() { return nombre; }
    public void setNombre(String nombre) { this.nombre = nombre; }

    public int getEdad() { return edad; }
    public void setEdad(int edad) { this.edad = edad; }

    public String getArchivoPath() { return archivoPath; }
    public void setArchivoPath(String archivoPath) { this.archivoPath = archivoPath; }
}
