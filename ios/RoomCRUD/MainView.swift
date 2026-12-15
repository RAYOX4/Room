//
//  MainView.swift
//  RoomCRUD
//
//  Pantalla principal (equivalente a MainActivity / activity_main.xml):
//  insertar, actualizar, eliminar y consultar usuarios con un archivo asociado.
//

import SwiftUI
import UniformTypeIdentifiers

struct MainView: View {
    @State private var id = ""
    @State private var nombre = ""
    @State private var edad = ""
    @State private var rutaArchivoSeleccionado = ""
    @State private var resultado = "Sin datos"
    @State private var mostrarSelector = false
    @State private var mensaje: String?

    @FocusState private var campoEnfocado: Campo?
    private enum Campo { case id, nombre, edad }

    private let userDao = AppDatabase.shared.userDao()
    /// Cola en segundo plano (equivalente a Executors.newSingleThreadExecutor()).
    private static let executor = DispatchQueue(label: "mx.tesoem.roomcrud.db")

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Gestión de Usuarios con Archivos (CRUD)")
                        .font(.system(size: 18, weight: .bold))
                        .padding(.bottom, 8)

                    TextField("ID (obligatorio para Actualizar o Eliminar)", text: $id)
                        .keyboardType(.numberPad)
                        .focused($campoEnfocado, equals: .id)
                        .textFieldStyle(.roundedBorder)

                    TextField("Nombre", text: $nombre)
                        .textContentType(.name)
                        .autocorrectionDisabled()
                        .focused($campoEnfocado, equals: .nombre)
                        .textFieldStyle(.roundedBorder)

                    TextField("Edad", text: $edad)
                        .keyboardType(.numberPad)
                        .focused($campoEnfocado, equals: .edad)
                        .textFieldStyle(.roundedBorder)

                    Button {
                        campoEnfocado = nil
                        mostrarSelector = true
                    } label: {
                        Label("Seleccionar archivo", systemImage: "doc.badge.plus")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)

                    Text("Ruta: " + (rutaArchivoSeleccionado.isEmpty
                                     ? "Ningún archivo seleccionado"
                                     : FileStorage.rutaAbsoluta(rutaArchivoSeleccionado)))
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                        .padding(.vertical, 4)

                    HStack(spacing: 8) {
                        botonAccion("Insertar", action: insertarUsuario)
                        botonAccion("Actualizar", action: actualizarUsuario)
                        botonAccion("Eliminar", role: .destructive, action: eliminarUsuario)
                    }

                    Button(action: mostrarUsuarios) {
                        Label("Actualizar lista", systemImage: "arrow.clockwise")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)

                    Text(resultado)
                        .font(.system(size: 16))
                        .frame(maxWidth: .infinity, minHeight: 150, alignment: .topLeading)
                        .textSelection(.enabled)
                        .padding(.top, 8)
                }
                .padding(16)
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("Room")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Listo") { campoEnfocado = nil }
                }
            }
            .fileImporter(isPresented: $mostrarSelector,
                          allowedContentTypes: [.item],
                          allowsMultipleSelection: false) { result in
                archivoSeleccionado(result)
            }
            .overlay(alignment: .bottom) { toast }
            .onAppear(perform: mostrarUsuarios)
        }
    }

    // MARK: - Componentes

    private func botonAccion(_ titulo: String,
                             role: ButtonRole? = nil,
                             action: @escaping () -> Void) -> some View {
        Button(role: role, action: action) {
            Text(titulo)
                .font(.system(size: 14, weight: .semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
    }

    /// Mensaje breve en la parte inferior (equivalente a Toast).
    @ViewBuilder
    private var toast: some View {
        if let mensaje {
            Text(mensaje)
                .font(.subheadline)
                .foregroundColor(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(Capsule().fill(Color.black.opacity(0.8)))
                .padding(.bottom, 24)
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .accessibilityAddTraits(.isStaticText)
        }
    }

    private func mostrarToast(_ texto: String) {
        withAnimation { mensaje = texto }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            if mensaje == texto {
                withAnimation { mensaje = nil }
            }
        }
    }

    // MARK: - Selección de archivo

    private func archivoSeleccionado(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let url = urls.first else { return }
            do {
                rutaArchivoSeleccionado = try FileStorage.copiarArchivoAAlmacenamientoInterno(desde: url)
                mostrarToast("Archivo guardado en almacenamiento interno")
            } catch {
                print("RoomDemo: Error copiando archivo: \(error)")
                mostrarToast("Error al guardar el archivo")
            }
        case .failure(let error):
            print("RoomDemo: Error en el selector: \(error)")
            mostrarToast("Error al guardar el archivo")
        }
    }

    // MARK: - CRUD

    private func insertarUsuario() {
        let nombre = nombre.trimmingCharacters(in: .whitespacesAndNewlines)
        let edadStr = edad.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !nombre.isEmpty, !edadStr.isEmpty else {
            mostrarToast("Completa nombre y edad"); return
        }
        guard let edad = Int(edadStr) else {
            mostrarToast("Edad inválida"); return
        }

        let nuevo = User(nombre: nombre, edad: edad, archivoPath: rutaArchivoSeleccionado)
        ejecutar(exito: "Usuario insertado") {
            try userDao.insertUser(nuevo)
            print("RoomDemo: Usuario insertado con archivo: \(nombre)")
            return true
        }
    }

    private func actualizarUsuario() {
        let idStr = id.trimmingCharacters(in: .whitespacesAndNewlines)
        let nombre = nombre.trimmingCharacters(in: .whitespacesAndNewlines)
        let edadStr = edad.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !idStr.isEmpty, !nombre.isEmpty, !edadStr.isEmpty else {
            mostrarToast("Ingresa ID, nombre y edad para actualizar"); return
        }
        guard let id = Int(idStr), let edad = Int(edadStr) else {
            mostrarToast("ID o Edad inválidos"); return
        }

        let user = User(id: id, nombre: nombre, edad: edad, archivoPath: rutaArchivoSeleccionado)
        ejecutar(exito: "Usuario actualizado", sinCambios: "No existe un usuario con ID \(id)") {
            let filas = try userDao.updateUser(user)
            print("RoomDemo: Usuario actualizado: ID \(id)")
            return filas > 0
        }
    }

    private func eliminarUsuario() {
        let idStr = id.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !idStr.isEmpty else {
            mostrarToast("Ingresa el ID del usuario a eliminar"); return
        }
        guard let id = Int(idStr) else {
            mostrarToast("ID inválido"); return
        }

        ejecutar(exito: "Usuario eliminado", sinCambios: "No existe un usuario con ID \(id)") {
            let filas = try userDao.deleteUserById(id)
            print("RoomDemo: Usuario eliminado: ID \(id)")
            return filas > 0
        }
    }

    private func mostrarUsuarios() {
        Self.executor.async {
            let texto: String
            do {
                let lista = try userDao.getAllUsers()
                if lista.isEmpty {
                    texto = "Sin usuarios registrados"
                } else {
                    texto = lista.map { u in
                        let ruta = u.archivoPath.isEmpty ? "Ninguno" : FileStorage.rutaAbsoluta(u.archivoPath)
                        return "ID: \(u.id)\nNombre: \(u.nombre)\nEdad: \(u.edad) años\nRuta Archivo: \(ruta)\n--------------------\n"
                    }.joined()
                }
            } catch {
                texto = "Error al consultar: \(error.localizedDescription)"
            }
            DispatchQueue.main.async {
                if resultado != texto { resultado = texto }
            }
        }
    }

    /// Ejecuta una operación de base de datos en segundo plano y actualiza la UI al terminar.
    private func ejecutar(exito: String,
                          sinCambios: String? = nil,
                          _ operacion: @escaping () throws -> Bool) {
        campoEnfocado = nil
        Self.executor.async {
            let texto: String
            var limpiar = false
            do {
                if try operacion() {
                    texto = exito
                    limpiar = true
                } else {
                    texto = sinCambios ?? exito
                }
            } catch {
                texto = error.localizedDescription
            }
            DispatchQueue.main.async {
                mostrarToast(texto)
                if limpiar { limpiarCampos() }
                mostrarUsuarios()
            }
        }
    }

    private func limpiarCampos() {
        id = ""
        nombre = ""
        edad = ""
        rutaArchivoSeleccionado = ""
    }
}

struct MainView_Previews: PreviewProvider {
    static var previews: some View {
        MainView()
    }
}
