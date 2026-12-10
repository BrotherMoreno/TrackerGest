# ML Kit: el plugin menciona reconocedores de otros alfabetos que esta app no usa.
# Sin estas reglas, R8 corta la build release con "Missing classes detected".
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**
-keep class com.yapetracker.notif.** { *; }
# ML Kit: no recortar el reconocedor de texto (evita fallos al leer capturas en la build release)
-keep class com.google.mlkit.** { *; }
-keep class com.google.android.gms.internal.mlkit_vision_text_common.** { *; }
-keep class com.google.android.gms.internal.mlkit_vision_text_latin.** { *; }
-dontwarn com.google.android.gms.internal.mlkit_vision_text_**
