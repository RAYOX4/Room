# Imagen base con Android SDK + JDK 17
FROM beevelop/android:v2026.03.1

# Directorio de trabajo
WORKDIR /app

# Copiar el proyecto
COPY . .

# Dar permisos de ejecución al wrapper
RUN chmod +x gradlew

# 1. Aceptar licencias del SDK e instalar la plataforma que necesita tu proyecto
RUN yes | sdkmanager --licenses --sdk_root=$ANDROID_SDK_ROOT && \
    yes | sdkmanager "platforms;android-37.0" --sdk_root=$ANDROID_SDK_ROOT

# 2. Crear local.properties para que Gradle sepa dónde está el SDK
RUN echo "sdk.dir=$ANDROID_SDK_ROOT" > local.properties

# Compilar el APK
CMD ["./gradlew", "assembleDebug", "--no-daemon"]