import 'package:flutter/material.dart';

void main() {
  runApp(MeuApp());
}

// =======================
// APP PRINCIPAL
// =======================
class MeuApp extends StatefulWidget {
  @override
  _MeuAppState createState() => _MeuAppState();
}

class _MeuAppState extends State<MeuApp> {
  bool darkMode = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dashboard Empresa',
      debugShowCheckedModeBanner: false,
      theme: darkMode ? ThemeData.dark() : ThemeData(primarySwatch: Colors.teal),
      home: TelaInicial(onToggleTheme: () {
        setState(() {
          darkMode = !darkMode;
        });
      }),
    );
  }
}

// =======================
// TELA INICIAL
// =======================
class TelaInicial extends StatefulWidget {
  final VoidCallback onToggleTheme;
  TelaInicial({required this.onToggleTheme});

  @override
  _TelaInicialState createState() => _TelaInicialState();
}

class _TelaInicialState extends State<TelaInicial> {
  TextEditingController _empresaController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        padding: EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.teal[100]!, Colors.teal[50]!],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Bem-vindo ao Dashboard',
                style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.teal[900]),
              ),
              SizedBox(height: 24),
              TextField(
                controller: _empresaController,
                decoration: InputDecoration(
                  labelText: 'Nome da Empresa',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
              SizedBox(height: 24),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 36, vertical: 16),
                  backgroundColor: Colors.orange[300],
                ),
                child: Text('Continuar', style: TextStyle(fontSize: 18)),
                onPressed: () {
                  String nome = _empresaController.text.trim();
                  if (nome.isEmpty) nome = "Empresa";
                  Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                          builder: (_) => DashboardScreen(
                                nomeEmpresa: nome,
                                onToggleTheme: widget.onToggleTheme,
                              )));
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =======================
// MODELOS
// =======================
enum Categoria { Reuniao, Entrega, Importante }
enum Prioridade { Baixa, Media, Alta }

extension CategoriaExt on Categoria {
  String get nome {
    switch (this) {
      case Categoria.Reuniao:
        return "Reunião";
      case Categoria.Entrega:
        return "Entrega";
      case Categoria.Importante:
        return "Importante";
    }
  }

  Color get cor {
    switch (this) {
      case Categoria.Reuniao:
        return Colors.blue[200]!;
      case Categoria.Entrega:
        return Colors.green[200]!;
      case Categoria.Importante:
        return Colors.red[200]!;
    }
  }

  IconData get icone {
    switch (this) {
      case Categoria.Reuniao:
        return Icons.people;
      case Categoria.Entrega:
        return Icons.local_shipping;
      case Categoria.Importante:
        return Icons.priority_high;
    }
  }
}

extension PrioridadeExt on Prioridade {
  String get nome {
    switch (this) {
      case Prioridade.Baixa:
        return "Baixa";
      case Prioridade.Media:
        return "Média";
      case Prioridade.Alta:
        return "Alta";
    }
  }

  Color get cor {
    switch (this) {
      case Prioridade.Baixa:
        return Colors.green[400]!;
      case Prioridade.Media:
        return Colors.orange[400]!;
      case Prioridade.Alta:
        return Colors.red[400]!;
    }
  }
}

class Tarefa {
  String descricao;
  DateTime dataHora;
  Categoria categoria;
  Prioridade prioridade;
  bool concluida;

  Tarefa({
    required this.descricao,
    required this.dataHora,
    required this.categoria,
    this.prioridade = Prioridade.Media,
    this.concluida = false,
  });
}

class Colaborador {
  String nome;
  String funcao;
  Colaborador({required this.nome, required this.funcao});
}

// =======================
// DASHBOARD
// =======================
class DashboardScreen extends StatefulWidget {
  final String nomeEmpresa;
  final VoidCallback onToggleTheme;

  DashboardScreen({required this.nomeEmpresa, required this.onToggleTheme});

  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;
  String filtro = "";

  List<Tarefa> tarefas = []; // Começa vazia
  List<Colaborador> colaboradores = []; // Começa vazia

  List<Widget> get _screens => [
        DashboardHome(
          tarefas: tarefas,
          filtro: filtro,
          onTarefaToggle: (t) => setState(() {}),
        ),
        AgendaScreen(
          tarefas: tarefas,
        ),
        EquipeScreenDynamic(colaboradores: colaboradores),
        RelatoriosScreen(tarefas: tarefas),
        ConfigScreen(onToggleTheme: widget.onToggleTheme),
      ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.nomeEmpresa)),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: Colors.teal),
              child: Text('Menu',
                  style: TextStyle(color: Colors.white, fontSize: 24)),
            ),
            _buildDrawerItem(Icons.dashboard, "Dashboard", 0),
            _buildDrawerItem(Icons.calendar_today, "Agenda", 1),
            _buildDrawerItem(Icons.people, "Equipe", 2),
            _buildDrawerItem(Icons.bar_chart, "Relatórios", 3),
            _buildDrawerItem(Icons.settings, "Configurações", 4),
          ],
        ),
      ),
      body: _screens[_selectedIndex],
      floatingActionButton: FloatingActionButton.extended(
        icon: Icon(Icons.add),
        label: Text("Nova Tarefa"),
        backgroundColor: Colors.teal,
        onPressed: _abrirModalNovaTarefa,
      ),
    );
  }

  ListTile _buildDrawerItem(IconData icon, String title, int index) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      selected: _selectedIndex == index,
      onTap: () {
        setState(() {
          _selectedIndex = index;
        });
        Navigator.pop(context);
      },
    );
  }

  void _abrirModalNovaTarefa() {
    final _descricaoController = TextEditingController();
    Categoria _categoria = Categoria.Reuniao;
    Prioridade _prioridade = Prioridade.Media;
    DateTime _data = DateTime.now();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(builder: (context, setStateModal) {
          return AlertDialog(
            title: Text("Nova Tarefa"),
            content: SingleChildScrollView(
              child: Column(
                children: [
                  TextField(
                    controller: _descricaoController,
                    decoration: InputDecoration(labelText: "Descrição"),
                  ),
                  SizedBox(height: 12),
                  DropdownButtonFormField<Categoria>(
                    value: _categoria,
                    decoration: InputDecoration(labelText: "Categoria"),
                    items: Categoria.values
                        .map((c) =>
                            DropdownMenuItem(value: c, child: Text(c.nome)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setStateModal(() => _categoria = val);
                    },
                  ),
                  SizedBox(height: 12),
                  DropdownButtonFormField<Prioridade>(
                    value: _prioridade,
                    decoration: InputDecoration(labelText: "Prioridade"),
                    items: Prioridade.values
                        .map((p) =>
                            DropdownMenuItem(value: p, child: Text(p.nome)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setStateModal(() => _prioridade = val);
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text("Cancelar")),
              ElevatedButton(
                  onPressed: () {
                    if (_descricaoController.text.trim().isEmpty) return;
                    setState(() {
                      tarefas.add(Tarefa(
                          descricao: _descricaoController.text.trim(),
                          dataHora: _data,
                          categoria: _categoria,
                          prioridade: _prioridade));
                    });
                    Navigator.pop(context);
                  },
                  child: Text("Adicionar")),
            ],
          );
        });
      },
    );
  }
}

// =======================
// AGENDA SIMPLES
// =======================
class AgendaScreen extends StatelessWidget {
  final List<Tarefa> tarefas;

  AgendaScreen({required this.tarefas});

  String formatarData(DateTime data) {
    return "${data.day.toString().padLeft(2, '0')}/${data.month.toString().padLeft(2, '0')}/${data.year}";
  }

  @override
  Widget build(BuildContext context) {
    if (tarefas.isEmpty) {
      return Center(child: Text("Nenhuma tarefa adicionada ainda"));
    }
    return ListView(
      padding: EdgeInsets.all(16),
      children: tarefas
          .map((t) => Card(
                color: t.categoria.cor,
                child: ListTile(
                  leading: Icon(t.categoria.icone),
                  title: Text(t.descricao),
                  subtitle:
                      Text("${t.categoria.nome} - ${t.prioridade.nome} - ${formatarData(t.dataHora)}"),
                ),
              ))
          .toList(),
    );
  }
}

// =======================
// EQUIPE DINÂMICA
// =======================
class EquipeScreenDynamic extends StatefulWidget {
  final List<Colaborador> colaboradores;
  EquipeScreenDynamic({required this.colaboradores});

  @override
  _EquipeScreenDynamicState createState() => _EquipeScreenDynamicState();
}

class _EquipeScreenDynamicState extends State<EquipeScreenDynamic> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.colaboradores.isEmpty
          ? Center(child: Text("Nenhum colaborador adicionado"))
          : ListView(
              padding: EdgeInsets.all(16),
              children: widget.colaboradores
                  .map((c) => Card(
                        child: ListTile(
                          leading: CircleAvatar(child: Icon(Icons.person)),
                          title: Text(c.nome),
                          subtitle: Text(c.funcao),
                        ),
                      ))
                  .toList(),
            ),
      floatingActionButton: FloatingActionButton.extended(
        icon: Icon(Icons.add),
        label: Text("Novo Colaborador"),
        onPressed: _abrirModalNovoColaborador,
      ),
    );
  }

  void _abrirModalNovoColaborador() {
    final _nomeController = TextEditingController();
    final _funcaoController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Adicionar Colaborador"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nomeController,
                decoration: InputDecoration(labelText: "Nome"),
              ),
              SizedBox(height: 12),
              TextField(
                controller: _funcaoController,
                decoration: InputDecoration(labelText: "Função"),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text("Cancelar")),
            ElevatedButton(
                onPressed: () {
                  if (_nomeController.text.trim().isEmpty ||
                      _funcaoController.text.trim().isEmpty) return;
                  setState(() {
                    widget.colaboradores.add(Colaborador(
                        nome: _nomeController.text.trim(),
                        funcao: _funcaoController.text.trim()));
                  });
                  Navigator.pop(context);
                },
                child: Text("Adicionar")),
          ],
        );
      },
    );
  }
}

// =======================
// RELATÓRIO SIMPLES
// =======================
class RelatoriosScreen extends StatelessWidget {
  final List<Tarefa> tarefas;
  RelatoriosScreen({required this.tarefas});

  @override
  Widget build(BuildContext context) {
    int concluidas = tarefas.where((t) => t.concluida).length;
    int pendentes = tarefas.length - concluidas;

    double total = tarefas.isEmpty ? 1 : tarefas.length.toDouble();
    double percConcluidas = concluidas / total;
    double percPendentes = pendentes / total;

    return Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
          Text("Relatório de Tarefas",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          SizedBox(height: 24),
          Text("Evolução de tarefas"),
          SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                  flex: (percConcluidas * 100).toInt(),
                  child: Container(height: 24, color: Colors.green)),
              Expanded(
                  flex: (percPendentes * 100).toInt(),
                  child: Container(height: 24, color: Colors.orange)),
            ],
          ),
          SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [Text("Concluídas"), Text("Pendentes")],
          ),
        ],
      ),
    );
  }
}

// =======================
// CONFIGURAÇÕES
// =======================
class ConfigScreen extends StatelessWidget {
  final VoidCallback onToggleTheme;
  ConfigScreen({required this.onToggleTheme});

  @override
  Widget build(BuildContext context) {
    return Center(
        child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text("Configurações", style: TextStyle(fontSize: 20)),
        SizedBox(height: 16),
        ElevatedButton(
          child: Text("Alternar Tema Claro/Escuro"),
          onPressed: onToggleTheme,
        ),
      ],
    ));
  }
}

// =======================
// DASHBOARD HOME
// =======================
class DashboardHome extends StatelessWidget {
  final List<Tarefa> tarefas;
  final Function(Tarefa)? onTarefaToggle;
  final String filtro;

  DashboardHome({required this.tarefas, this.onTarefaToggle, required this.filtro});

  @override
  Widget build(BuildContext context) {
    int concluidas = tarefas.where((t) => t.concluida).length;
    int pendentes = tarefas.length - concluidas;
    double progresso = tarefas.isEmpty ? 0 : concluidas / tarefas.length;

    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Resumo",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          SizedBox(height: 16),
          LinearProgressIndicator(value: progresso, minHeight: 10),
          SizedBox(height: 8),
          Text("$concluidas concluídas / $pendentes pendentes"),
          SizedBox(height: 24),
          Text("Tarefas",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          ...tarefas.map((t) => Card(
                color: t.categoria.cor,
                child: ListTile(
                  leading: Icon(t.categoria.icone, color: Colors.black),
                  title: Text(t.descricao),
                  subtitle: Text("${t.categoria.nome} - ${t.prioridade.nome}"),
                  trailing: Checkbox(
                    value: t.concluida,
                    onChanged: (val) {
                      t.concluida = val ?? false;
                      if (onTarefaToggle != null) onTarefaToggle!(t);
                    },
                  ),
                ),
              )),
        ],
      ),
    );
  }
}