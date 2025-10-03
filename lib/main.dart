import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gasto Diario',
      theme: ThemeData(primarySwatch: Colors.teal),
      home: GastoDiarioScreen(),
    );
  }
}

class GastoDiarioScreen extends StatefulWidget {
  @override
  _GastoDiarioScreenState createState() => _GastoDiarioScreenState();
}

class _GastoDiarioScreenState extends State<GastoDiarioScreen> {
  List<Map<String, dynamic>> _gastos = [];
  final _conceptoController = TextEditingController();
  final _montoController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cargarGastos(); 
  }

  void _cargarGastos() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? gastosString = prefs.getString('gastos');
    if (gastosString != null) {
      List<dynamic> gastosJson = jsonDecode(gastosString);
      setState(() {
        _gastos.clear();
        _gastos.addAll(
          gastosJson.map(
            (e) => {'concepto': e['concepto'], 'monto': e['monto']},
          ),
        );
      });
    }
  }

  void _agregarGasto() async {
    final concepto = _conceptoController.text;
    final monto = double.tryParse(_montoController.text);

    if (concepto.isEmpty || monto == null) return;

    setState(() {
      _gastos.add({'concepto': concepto, 'monto': monto});
    });

    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString('gastos', jsonEncode(_gastos));

    _conceptoController.clear();
    _montoController.clear();
  }

  double get _total {
    return _gastos.fold(0, (sum, item) => sum + item['monto']);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.account_balance_wallet, color: Colors.white),
            SizedBox(width: 8),
            Text(
              "Mi monedero",
              style: TextStyle(fontSize: 25, color: Colors.white),
            ),
          ],
        ),
        centerTitle: false,
        backgroundColor: Color.fromRGBO(53, 132, 65, 0.5),
        elevation: 0,
      ),

      body: Column(
        children: [
          Container(
            padding: EdgeInsets.all(16),
            child: Text(
              "Total: \$${_total.toStringAsFixed(2)}",
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _conceptoController,
                    decoration: InputDecoration(labelText: "Concepto"),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _montoController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(labelText: "Monto"),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.add_circle, color: Colors.teal, size: 32),
                  onPressed: _agregarGasto,
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(15, 10, 15, 0),
              itemCount: _gastos.length,
              itemBuilder: (context, index) {
                final gasto = _gastos[index];
                return Card(
                  color: Color.fromRGBO(200, 234, 205, 1),
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: Icon(
                      Icons.monetization_on, 
                      color: Colors.teal[800],
                      size: 30,
                    ),
                    title: Text(
                      gasto['concepto'],
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    trailing: Text(
                      "\$${gasto['monto']}",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

