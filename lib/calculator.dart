import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';

class Calculator extends StatefulWidget {
  const Calculator({Key? key}) : super(key: key);

  @override
  State<Calculator> createState() => _CalculatorState();
}

class _CalculatorState extends State<Calculator> {
  String _expression = '';
  String _result = '';
  bool _isRad = true; // true = radians, false = degrees

  final _buttonStyle = const TextStyle(fontSize: 20);

  void _append(String s) {
    setState(() {
      _expression += s;
    });
  }

  void _clear() {
    setState(() {
      _expression = '';
      _result = '';
    });
  }

  void _delete() {
    if (_expression.isEmpty) return;
    setState(() {
      _expression = _expression.substring(0, _expression.length - 1);
    });
  }

  void _toggleDegRad() {
    setState(() {
      _isRad = !_isRad;
    });
  }

  void _evaluate() {
    try {
      String exp = _expression;

      // Replace pretty operators with parser-friendly ones
      exp = exp.replaceAll('×', '*').replaceAll('÷', '/');
      exp = exp.replaceAll('π', math.pi.toString());
      exp = exp.replaceAll('e', math.e.toString());

      // Handle factorials written as N! (e.g., 5! -> 120)
      exp = exp.replaceAllMapped(RegExp(r'(\d+)!'), (m) {
        final n = int.tryParse(m[1] ?? '0') ?? 0;
        if (n < 0) return '0';
        BigInt fact = BigInt.one;
        for (int i = 1; i <= n; i++) fact *= BigInt.from(i);
        return fact.toString();
      });

      // If degrees are in use, convert argument of trig functions to radians
      if (!_isRad) {
        exp = exp
            .replaceAllMapped(RegExp(r'sin\(([^)]+)\)'), (m) => 'sin((${m[1]})*(${math.pi}/180))')
            .replaceAllMapped(RegExp(r'cos\(([^)]+)\)'), (m) => 'cos((${m[1]})*(${math.pi}/180))')
            .replaceAllMapped(RegExp(r'tan\(([^)]+)\)'), (m) => 'tan((${m[1]})*(${math.pi}/180))');
      }

      Parser p = Parser();
      Expression parsed = p.parse(exp);

      ContextModel cm = ContextModel();

      double eval = parsed.evaluate(EvaluationType.REAL, cm);

      setState(() {
        _result = eval.toString();
      });
    } catch (e) {
      setState(() {
        _result = 'Error';
      });
    }
  }

  // Factorial handled in _evaluate by replacing occurrences like `5!`.

  Widget _buildButton(String label,
      {Color? color, Color? textColor, void Function()? onTap}) {
    return Padding(
      padding: const EdgeInsets.all(6.0),
      child: ElevatedButton(
        onPressed: onTap ?? () => _append(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: color ?? Colors.grey[200],
          padding: const EdgeInsets.all(18),
        ),
        child: Text(
          label,
          style: textColor != null
              ? _buttonStyle.copyWith(color: textColor)
              : _buttonStyle,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scientific Calculator'),
        actions: [
          IconButton(
            icon: Icon(_isRad ? Icons.explore : Icons.square_foot),
            tooltip: _isRad ? 'Radians' : 'Degrees',
            onPressed: _toggleDegRad,
          )
        ],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 2,
            child: Container(
              color: isDark ? Colors.black12 : Colors.grey[100],
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    reverse: true,
                    child: Text(
                      _expression.isEmpty ? '0' : _expression,
                      style: const TextStyle(fontSize: 28),
                    ),
                  ),
                  Text(
                    _result,
                    style: const TextStyle(fontSize: 22, color: Colors.blueGrey),
                  )
                ],
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: Container(
              padding: const EdgeInsets.all(6),
              child: GridView.count(
                crossAxisCount: 4,
                childAspectRatio: 1.2,
                children: [
                  _buildButton('C', color: Colors.redAccent, textColor: Colors.white, onTap: _clear),
                  _buildButton('⌫', onTap: _delete),
                  _buildButton('(', onTap: () => _append('(')),
                  _buildButton(')', onTap: () => _append(')')),

                  _buildButton('sin', onTap: () => _append('sin(')),
                  _buildButton('cos', onTap: () => _append('cos(')),
                  _buildButton('tan', onTap: () => _append('tan(')),
                  _buildButton('÷', color: Colors.orangeAccent, textColor: Colors.white, onTap: () => _append('÷')),

                  _buildButton('ln', onTap: () => _append('ln(')),
                  _buildButton('log', onTap: () => _append('log(')),
                  _buildButton('√', onTap: () => _append('sqrt(')),
                  _buildButton('×', color: Colors.orangeAccent, textColor: Colors.white, onTap: () => _append('×')),

                  _buildButton('7', onTap: () => _append('7')),
                  _buildButton('8', onTap: () => _append('8')),
                  _buildButton('9', onTap: () => _append('9')),
                  _buildButton('-', color: Colors.orangeAccent, textColor: Colors.white, onTap: () => _append('-')),

                  _buildButton('4', onTap: () => _append('4')),
                  _buildButton('5', onTap: () => _append('5')),
                  _buildButton('6', onTap: () => _append('6')),
                  _buildButton('+', color: Colors.orangeAccent, textColor: Colors.white, onTap: () => _append('+')),

                  _buildButton('1', onTap: () => _append('1')),
                  _buildButton('2', onTap: () => _append('2')),
                  _buildButton('3', onTap: () => _append('3')),
                  _buildButton('^', onTap: () => _append('^')),

                  _buildButton('0', onTap: () => _append('0')),
                  _buildButton('.', onTap: () => _append('.')),
                  _buildButton('π', onTap: () => _append('π')),
                  _buildButton('=', color: Colors.blueAccent, textColor: Colors.white, onTap: _evaluate),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}