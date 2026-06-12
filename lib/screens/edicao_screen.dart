import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../database/db_helper.dart';
import '../models/entrega.dart';

class EdicaoScreen extends StatefulWidget {
  final Entrega entrega;
  const EdicaoScreen({super.key, required this.entrega});

  @override
  State<EdicaoScreen> createState() => _EdicaoScreenState();
}

class _EdicaoScreenState extends State<EdicaoScreen> {
  late TextEditingController _codigoCtrl;
  late TextEditingController _destinatarioCtrl;
  late TextEditingController _enderecoCtrl;
  late String _status;
  bool _salvando = false;

  // Localização
  LatLng? _posicaoAtual;
  late LatLng _posicaoOriginal; // posição que estava salva no banco
  StreamSubscription<Position>? _streamLocalizacao;
  final MapController _mapController = MapController();

  final _statusOpcoes = [
    'pendente',
    'saiu para entrega',
    'em transporte',
    'entregue',
  ];

  @override
  void initState() {
    super.initState();
    _codigoCtrl = TextEditingController(text: widget.entrega.codigo);
    _destinatarioCtrl = TextEditingController(
      text: widget.entrega.destinatario,
    );
    _enderecoCtrl = TextEditingController(text: widget.entrega.endereco);
    _status = widget.entrega.status;

    // Posição original vinda do banco
    _posicaoOriginal = LatLng(
      widget.entrega.latitude,
      widget.entrega.longitude,
    );

    _iniciarRastreamento();
  }

  @override
  void dispose() {
    _streamLocalizacao?.cancel();
    super.dispose();
  }

  Future<void> _iniciarRastreamento() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }

    // Posição inicial imediata
    final posInicial = await Geolocator.getCurrentPosition();
    if (mounted) {
      setState(() {
        _posicaoAtual = LatLng(posInicial.latitude, posInicial.longitude);
      });
    }

    // Stream em tempo real
    _streamLocalizacao =
        Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            distanceFilter: 5,
          ),
        ).listen((position) {
          if (mounted) {
            setState(() {
              _posicaoAtual = LatLng(position.latitude, position.longitude);
            });
          }
        });
  }

  bool get _posicaoDiferente {
    if (_posicaoAtual == null) return false;
    final dist = const Distance().as(
      LengthUnit.Meter,
      _posicaoOriginal,
      _posicaoAtual!,
    );
    return dist > 10; // considera diferente se mais de 10 metros
  }

  Future<void> _salvar() async {
    if (_codigoCtrl.text.isEmpty ||
        _destinatarioCtrl.text.isEmpty ||
        _enderecoCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Preencha todos os campos!'),
          backgroundColor: const Color(0xFFEF4444),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }

    if (_posicaoAtual == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Aguardando localização GPS...'),
          backgroundColor: const Color(0xFFD97706),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }

    setState(() => _salvando = true);

    try {
      final agora = DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now());

      await DBHelper.atualizar(
        Entrega(
          id: widget.entrega.id,
          codigo: _codigoCtrl.text,
          destinatario: _destinatarioCtrl.text,
          endereco: _enderecoCtrl.text,
          status: _status,
          latitude: _posicaoAtual!.latitude,
          longitude: _posicaoAtual!.longitude,
          dataHora: agora,
          firebaseKey: widget.entrega.firebaseKey, // ← adiciona essa linha
        ),
      );

      // Atualiza a posição original para a nova posição salva
      setState(() {
        _posicaoOriginal = _posicaoAtual!;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Entrega atualizada!'),
            backgroundColor: const Color(0xFF16A34A),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
        await Future.delayed(const Duration(seconds: 1));
        if (mounted) Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro: $e'),
            backgroundColor: const Color(0xFFEF4444),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        style: const TextStyle(
          fontSize: 15,
          color: Color(0xFF0F172A),
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
          prefixIcon: Icon(icon, color: const Color(0xFF94A3B8), size: 20),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
      ),
    );
  }

  Widget _buildMapa() {
    return Container(
      height: 280,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.hardEdge,
      child: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _posicaoOriginal,
              initialZoom: 16,
            ),
            children: [
              // Tiles CartoDB
              TileLayer(
                urlTemplate:
                    'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png',
                subdomains: const ['a', 'b', 'c', 'd'],
                userAgentPackageName: 'com.example.app',
              ),

              // Linha azul tracejada entre posição original e atual
              if (_posicaoDiferente && _posicaoAtual != null)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: [_posicaoOriginal, _posicaoAtual!],
                      color: const Color(0xFF2563EB),
                      strokeWidth: 3,
                      pattern: StrokePattern.dashed(segments: [10, 6]),
                    ),
                  ],
                ),

              // Marcador da posição ORIGINAL (onde foi salvo antes)
              MarkerLayer(
                markers: [
                  Marker(
                    point: _posicaoOriginal,
                    width: 40,
                    height: 40,
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF2563EB),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(
                              0xFF2563EB,
                            ).withValues(alpha: 0.4),
                            blurRadius: 8,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.place_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                ],
              ),

              // Marcador do CARRINHO em tempo real
              if (_posicaoAtual != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _posicaoAtual!,
                      width: 48,
                      height: 48,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _posicaoDiferente
                                ? const Color(0xFFD97706)
                                : const Color(0xFF16A34A),
                            width: 3,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.15),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.local_shipping_rounded,
                          color: _posicaoDiferente
                              ? const Color(0xFFD97706)
                              : const Color(0xFF16A34A),
                          size: 22,
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),

          // Badge GPS
          Positioned(
            top: 10,
            right: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 6,
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _posicaoAtual != null
                          ? const Color(0xFF16A34A)
                          : const Color(0xFFD97706),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _posicaoAtual != null ? 'GPS ativo' : 'Buscando...',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: _posicaoAtual != null
                          ? const Color(0xFF16A34A)
                          : const Color(0xFFD97706),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Badge de distância (aparece só se estiver em lugar diferente)
          if (_posicaoDiferente && _posicaoAtual != null)
            Positioned(
              top: 10,
              left: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFD97706),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 6,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.straighten_rounded,
                      color: Colors.white,
                      size: 12,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${const Distance().as(LengthUnit.Meter, _posicaoOriginal, _posicaoAtual!).toStringAsFixed(0)}m da entrega',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Coordenadas atuais
          if (_posicaoAtual != null)
            Positioned(
              bottom: 10,
              left: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 6,
                    ),
                  ],
                ),
                child: Text(
                  '${_posicaoAtual!.latitude.toStringAsFixed(5)}, ${_posicaoAtual!.longitude.toStringAsFixed(5)}',
                  style: const TextStyle(
                    fontSize: 10,
                    fontFamily: 'monospace',
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Editar Entrega'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Mapa
            const Text(
              'Localização',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF94A3B8),
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 12),
            _buildMapa(),
            const SizedBox(height: 8),

            // Legenda
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.place_rounded,
                  size: 14,
                  color: Color(0xFF2563EB),
                ),
                const SizedBox(width: 4),
                const Text(
                  'Posição salva',
                  style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                ),
                const SizedBox(width: 16),
                Icon(
                  Icons.local_shipping_rounded,
                  size: 14,
                  color: _posicaoDiferente
                      ? const Color(0xFFD97706)
                      : const Color(0xFF16A34A),
                ),
                const SizedBox(width: 4),
                Text(
                  _posicaoDiferente
                      ? 'Você (posição diferente)'
                      : 'Você (mesma posição)',
                  style: TextStyle(
                    fontSize: 12,
                    color: _posicaoDiferente
                        ? const Color(0xFFD97706)
                        : const Color(0xFF16A34A),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Campos
            const Text(
              'Informações da entrega',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF94A3B8),
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 12),
            _buildField(
              controller: _codigoCtrl,
              label: 'Código da Entrega',
              icon: Icons.tag_rounded,
            ),
            const SizedBox(height: 12),
            _buildField(
              controller: _destinatarioCtrl,
              label: 'Destinatário',
              icon: Icons.person_outline_rounded,
            ),
            const SizedBox(height: 12),
            _buildField(
              controller: _enderecoCtrl,
              label: 'Endereço',
              icon: Icons.location_on_outlined,
            ),
            const SizedBox(height: 24),

            // Status
            const Text(
              'Status da entrega',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF94A3B8),
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0F172A).withValues(alpha: 0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: DropdownButtonFormField<String>(
                initialValue: _status,
                decoration: InputDecoration(
                  prefixIcon: const Icon(
                    Icons.local_shipping_outlined,
                    color: Color(0xFF94A3B8),
                    size: 20,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                ),
                items: _statusOpcoes
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (v) => setState(() => _status = v!),
              ),
            ),
            const SizedBox(height: 32),

            // Botão salvar
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: _salvando ? null : _salvar,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: _salvando
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.my_location_rounded, size: 18),
                          SizedBox(width: 8),
                          Text(
                            'Salvar Alterações',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
