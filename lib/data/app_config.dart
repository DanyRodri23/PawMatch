/// Interruptores generales de la app.
class AppConfig {
  /// false = todo gratis (todos ven sus likes completos).
  /// (Ahora está en true: se ve el borroso y la oferta Plus, pero el pago
  ///  real todavía no está conectado: dice "muy pronto".)
  /// true  = se activa PawMatch Plus: los usuarios "Free" ven los likes
  ///         borrosos y se les ofrece pagar.
  /// Se cambia a true cuando la app tenga suficientes usuarios.
  static const bool paywallEnabled = true;
}
