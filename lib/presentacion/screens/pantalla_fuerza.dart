// INICIO DEL ARCHIVO pantalla_imc.dart

// Flutter aporta los widgets, el estado y los mensajes visuales de la pantalla.
import 'package:flutter/material.dart';

// Esta clase usa la capa de datos para recordar las últimas medidas.
import '../../data/preferencias_compartidas.dart';
// El dominio define el tipo exacto del resultado que devuelve el caso de uso.
import '../../domain/entidad_fuerza.dart';
// Este caso de uso interpreta las entradas y calcula el índice.
import '../../usecase/entidad_usecase.dart';
// Estos widgets separados mantienen reutilizables los campos y el resultado.
import '../widgets/campo_medida.dart';
import '../widgets/panel_resultado.dart';

/// INICIO DE LA CLASE PantallaIMC
/// Pantalla principal donde se escriben las medidas y se ve el resultado.
class PantallaFuerza extends StatefulWidget {
  /// Constructor constante para crear la pantalla desde MaterialApp.
  const PantallaFuerza({super.key});

  /// Crea el estado que conserva controladores, errores y resultado.
  @override
  State<PantallaFuerza> createState() => _PantallaFuerzaState();
}

/// FIN DE LA CLASE PantallaIMC

/// INICIO DE LA CLASE _PantallaIMCState
/// Mantiene los datos que pueden cambiar mientras la pantalla está abierta.
class _PantallaFuerzaState extends State<PantallaFuerza> {
  /// Controla el texto del campo de peso y comienza con un ejemplo editable.
  final TextEditingController _masaController = TextEditingController(
    text: '68',
  );

  /// Controla el texto de estatura y comienza con un ejemplo editable.
  final TextEditingController _estaturaController = TextEditingController(
    text: '1.70',
  );

  /// Reglas que convierten las entradas, las validan y calculan el índice.
  final EntidadUseCase _casoDeUso = const EntidadUseCase();

  /// Acceso a preferencias locales para cargar, guardar y eliminar medidas.
  final PreferenciasCompartidas _preferencias = PreferenciasCompartidas();

  /// Resultado numérico que se muestra solo después de un cálculo válido.
  double? _resultado;

  /// Mensaje de validación que se muestra si el usuario escribe datos erróneos.
  String? _error;

  /// Aviso separado para problemas al guardar o cargar preferencias locales.
  String? _avisoPreferencias;

  /// Desactiva los campos y botones mientras se consultan medidas guardadas.
  bool _cargandoPreferencias = true;

  /// Al abrir la pantalla, recupera las medidas guardadas si existen.
  @override
  void initState() {
    super.initState();
    _cargarMedidasGuardadas();
  }

  /// Carga las últimas medidas; si no existen, conserva los valores de ejemplo.
  Future<void> _cargarMedidasGuardadas() async {
    // El aviso local permite informar fallos sin impedir el uso de la calculadora.
    String? aviso;

    try {
      // Solicita a la capa de datos el conjunto completo de medidas guardadas.
      final DatosFuerza? medidas = await _preferencias.cargarMedidas();

      // No modifica controladores si la pantalla ya se cerró durante la lectura.
      if (!mounted) {
        return;
      }

      // Cuando hay datos, los convierte a texto para rellenar los campos.
      if (medidas != null) {
        _masaController.text = medidas.masaKg.toString();
        _estaturaController.text = medidas.aceleracionMS.toString();
      }
    } catch (_) {
      // Conserva los ejemplos si el dispositivo no pudo leer sus preferencias.
      aviso = 'No se pudieron cargar las medidas guardadas.';
    }

    // Actualiza el estado solo si la pantalla continúa activa.
    if (!mounted) {
      return;
    }

    setState(() {
      _avisoPreferencias = aviso;
      _cargandoPreferencias = false;
    });
  }

  /// Valida y calcula el IMC; después intenta recordar las medidas utilizadas.
  Future<void> _calcularIMC() async {
    // El resultado reúne el valor calculado y las medidas que lo produjeron.
    late final ResultadoIMC resultado;

    try {
      // El caso de uso valida ambos campos antes de realizar el cálculo.
      resultado = _casoDeUso.ejecutar(
        masaTexto: _masaController.text,
        aceleracionTexto: _estaturaController.text,
      );
    } on FormatException catch (error) {
      // Presenta el motivo de entrada inválida y quita cualquier valor anterior.
      setState(() {
        _error = error.message.toString();
        _resultado = null;
        _avisoPreferencias = null;
      });
      return;
    }

    // Muestra el resultado de inmediato, sin depender de que se pueda guardar.
    setState(() {
      _error = null;
      _avisoPreferencias = null;
      _resultado = resultado.indice;
    });

    try {
      // Persiste solo medidas que ya pasaron todas las validaciones.
      await _preferencias.guardarMedidas(resultado.medidas);
    } catch (_) {
      // Si falla el guardado, el cálculo se conserva y se muestra un aviso.
      if (!mounted) {
        return;
      }
      setState(() {
        _avisoPreferencias =
            'El resultado se calculó, pero no se pudo guardar.';
      });
    }
  }

  /// Vacía el formulario, borra el resultado y elimina las medidas guardadas.
  Future<void> _limpiarCampos() async {
    // Quita el texto de ambos controladores para dejar vacíos los campos.
    _masaController.clear();
    _estaturaController.clear();

    // Quita los mensajes y el resultado anterior de la interfaz.
    setState(() {
      _resultado = null;
      _error = null;
      _avisoPreferencias = null;
    });

    try {
      // Elimina las preferencias para que no se repueblen al reabrir la app.
      await _preferencias.eliminarMedidas();
    } catch (_) {
      // Informa si el formulario quedó vacío, pero las preferencias no se borraron.
      if (!mounted) {
        return;
      }
      setState(() {
        _avisoPreferencias = 'No se pudieron borrar las medidas guardadas.';
      });
    }
  }

  /// Libera los recursos de los campos cuando Flutter destruye esta pantalla.
  @override
  void dispose() {
    _masaController.dispose();
    _estaturaController.dispose();
    super.dispose();
  }

  /// Construye todos los componentes visibles de la pantalla.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Barra superior que identifica la función de esta pantalla.
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Calcular una fuerza'),
      ),

      // SafeArea evita que el contenido quede debajo de bordes del sistema.
      body: SafeArea(
        // Permite desplazar la tarjeta en ventanas pequeñas o con teclado abierto.
        child: SingleChildScrollView(
          // Añade separación para que la tarjeta no toque los bordes.
          child: Padding(
            padding: const EdgeInsets.all(20),
            // Centra y limita el ancho para mantener legible el formulario.
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                // Agrupa título, campos, mensajes y botones en una tarjeta.
                child: Card(
                  color: Colors.white,
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    // Coloca cada parte del formulario de arriba hacia abajo.
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Icono que representa el registro de peso.
                        const Icon(
                          Icons.monitor_weight_outlined,
                          size: 48,
                          color: Color(0xFF1565C0),
                        ),
                        const SizedBox(height: 12),

                        // Título principal de la tarjeta.
                        Text(
                          'Calcula el resultado',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),

                        // Campo que recibe el peso en kilogramos.
                        CampoMedida(
                          controller: _masaController,
                          etiqueta: 'Masa',
                          unidad: 'kg',
                          icono: Icons.monitor_weight,
                          habilitado: !_cargandoPreferencias,
                        ),
                        const SizedBox(height: 16),

                        // Campo que recibe la estatura en metros.
                        CampoMedida(
                          controller: _estaturaController,
                          etiqueta: 'Aceleracion',
                          unidad: 'm/s',
                          icono: Icons.fast_forward,
                          habilitado: !_cargandoPreferencias,
                        ),
                        const SizedBox(height: 12),


                        // Indicador visible mientras se consultan las preferencias.
                        if (_cargandoPreferencias)
                          const Center(child: CircularProgressIndicator()),

                        // Mensaje para problemas de lectura o escritura local.
                        if (_avisoPreferencias != null)
                          Text(
                            _avisoPreferencias!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),

                        // Mensaje que explica por qué no se pudo calcular.
                        if (_error != null)
                          Text(
                            _error!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        if (_error != null || _avisoPreferencias != null)
                          const SizedBox(height: 12),

                        // El panel se crea solo después de un cálculo correcto.
                        if (_resultado != null)
                          PanelResultado(
                            resultado: _casoDeUso.formatearResultado(
                              _resultado!,
                            ),
                          ),
                        const SizedBox(height: 24),

                        // Fila que alinea el botón principal y la acción de limpiar.
                        Row(
                          children: [
                            // Expanded reparte el espacio disponible entre los botones.
                            Expanded(
                              child: ElevatedButton.icon(
                                // Desactiva el cálculo mientras se cargan preferencias.
                                onPressed: _cargandoPreferencias
                                    ? null
                                    : _calcularIMC,
                                icon: const Icon(Icons.calculate_outlined),
                                label: const Text('Calcular'),
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            // El segundo botón limpia campos, resultado y medidas guardadas.
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _cargandoPreferencias
                                    ? null
                                    : _limpiarCampos,
                                icon: const Icon(Icons.cleaning_services),
                                label: const Text('Limpiar'),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
