import 'package:flutter/material.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  // Correo de contacto: cambiar por el definitivo antes de lanzar.
  static const String contactEmail = "[correo de contacto de PawMatch]";

  static const String _text = '''
POLÍTICA DE PRIVACIDAD – PAWMATCH

Última actualización: diciembre de 2026.

En PawMatch cuidamos tus datos. Aquí te explicamos qué información recogemos, para qué la usamos y qué puedes hacer con ella.

1. QUIÉN SOMOS
PawMatch es una aplicación para conectar a dueños de mascotas. Quien responde por tus datos es el equipo de PawMatch (Costa Rica). Contacto: $contactEmail.

2. QUÉ INFORMACIÓN RECOGEMOS
• Cuenta: tu número de teléfono, correo o cuenta de Google con la que inicias sesión.
• Tu perfil: nombre, edad, género, descripción, Instagram (si lo agregas) y tus fotos.
• El perfil de tu mascota: nombre, raza, edad, tamaño, energía, intereses, lo que busca, fotos y videos, y certificados de pedigrí o vacunas si decides subirlos.
• Verificación: si decides verificar tu cuenta, una foto de tu documento de identidad y una selfie. Esta información es privada: solo tú puedes verla en la app y no se muestra a otros usuarios.
• Ubicación aproximada: solo tu provincia y un punto aproximado (el centro de un cantón cercano), nunca tu ubicación exacta. Sirve para mostrar distancias aproximadas.
• Actividad en la app: los "me gusta" y "no", tus matches y los mensajes, fotos y audios que envías en los chats.
• Datos técnicos: información básica para enviarte notificaciones y para que la app funcione.

3. PARA QUÉ USAMOS TU INFORMACIÓN
• Mostrar tu perfil y el de tu mascota a otras personas y proponerte perfiles.
• Crear matches y permitir los chats.
• Calcular distancias aproximadas y aplicar tus filtros.
• Verificar perfiles, certificados y prevenir fraudes o abusos.
• Enviarte avisos de mensajes, likes y matches.
• Mejorar la seguridad y el funcionamiento de PawMatch.

4. QUÉ VEN OTRAS PERSONAS
Otros usuarios pueden ver el perfil de tu mascota, tus fotos, tu nombre, provincia y la distancia aproximada (si no la ocultas). No ven tu número de teléfono, tu correo, tus documentos ni tu selfie de verificación.

5. CON QUIÉN COMPARTIMOS DATOS
No vendemos tus datos. Usamos proveedores que nos ayudan a operar la app: Google Firebase (cuentas, base de datos y notificaciones) y Cloudinary (almacenamiento de fotos y videos). Ellos solo tratan los datos para prestarnos el servicio. También podemos compartir información si una autoridad competente lo exige por ley.

6. CUÁNTO TIEMPO LA GUARDAMOS
Guardamos tu información mientras tengas tu cuenta. Si borras tu cuenta, se eliminan tu perfil, tu mascota, tus likes, matches y chats. Algunas copias técnicas pueden tardar un tiempo en desaparecer de nuestros proveedores.

7. TUS DERECHOS
Puedes acceder a tu información, corregirla y eliminarla. Puedes editar tu perfil en cualquier momento y borrar tu cuenta desde Ajustes → "Borrar cuenta". También puedes escribirnos a $contactEmail para ejercer tus derechos conforme a la legislación de Costa Rica sobre protección de datos personales.

8. SEGURIDAD
Aplicamos medidas técnicas para proteger tu información, como reglas de acceso a la base de datos. Ningún sistema es 100 % seguro, pero trabajamos para reducir los riesgos.

9. MENORES DE EDAD
PawMatch es solo para personas mayores de 18 años. Si descubrimos que una persona menor de edad creó una cuenta, la eliminaremos.

10. CAMBIOS A ESTA POLÍTICA
Si cambiamos esta política, te avisaremos dentro de la app. Seguir usando PawMatch después del aviso significa que aceptas los cambios.

11. CONTACTO
Si tienes dudas sobre tu privacidad, escríbenos a $contactEmail.
''';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text("Política de privacidad"),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: const SingleChildScrollView(
            child: Text(
              _text,
              style: TextStyle(fontSize: 15, height: 1.5, color: Colors.black87),
            ),
          ),
        ),
      ),
    );
  }
}
