
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'main.dart';
import 'data.dart';
import 'database.dart';

class AdminHomeScreen extends StatefulWidget {
  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  @override
  Widget build(BuildContext context) {
    int registrationCount = registrations.length;
    int studentCount = students.length;

    return Scaffold(
      appBar: schoolBar('Admin panel'),
      body: ListView(
        padding: EdgeInsets.all(12),
        children: [
          headerBox('Signed in as', 'Admin', userEmail),
          Row(
            children: [
              Expanded(
                child: softCard(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Icon(Icons.assignment, color: purple, size: 30),
                        Text('$registrationCount', style: titleStyle),
                        Text('Registrations'),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: softCard(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Icon(Icons.school, color: teal, size: 30),
                        Text('$studentCount', style: titleStyle),
                        Text('Students'),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          heading('What do you want to do?'),
          softCard(
            child: ListTile(
              leading: roundIcon(Icons.add, purple),
              title: Text('Add registration', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('Register a student in an activity'),
              trailing: Icon(Icons.chevron_right),
              onTap: () {
                selectedRecord = [];
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ActivityFormScreen()),
                ).then((value) {
                  setState(() {});
                });
              },
            ),
          ),
          softCard(
            child: ListTile(
              leading: roundIcon(Icons.list_alt, magenta),
              title: Text('All registrations', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('See, change or delete'),
              trailing: Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ReportScreen()),
                ).then((value) {
                  setState(() {});
                });
              },
            ),
          ),


          softCard(
            child: ListTile(
              leading: roundIcon(Icons.logout, Colors.grey),
              title: Text('Log out', style: TextStyle(fontWeight: FontWeight.bold)),
              trailing: Icon(Icons.chevron_right),
              onTap: () {
                logOut(context);
              },
            ),
          ),
          softCard(
            child: ListTile(
              leading: roundIcon(Icons.close, Colors.grey),
              title: Text('Close', style: TextStyle(fontWeight: FontWeight.bold)),
              trailing: Icon(Icons.chevron_right),
              onTap: () {
                closeApp(context);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class ReportScreen extends StatefulWidget {
  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  @override
  Widget build(BuildContext context) {
    int allTotal = 0;
    for (var r in registrations) {
      allTotal = allTotal + int.parse(r[5]);
    }

    return Scaffold(
      appBar: schoolBar('Activity registrations'),
      body: ListView(
        padding: EdgeInsets.all(12),
        children: [
          headerBox('Activity registrations', '${registrations.length} saved', 'Total: $allTotal OMR'),
          SizedBox(height: 4),
          ElevatedButton(
            onPressed: () {
              selectedRecord = [];
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => ActivityFormScreen()),
              ).then((value) {
                setState(() {});
              });
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add),
                SizedBox(width: 8),
                Text('Add registration'),
              ],
            ),
          ),
          SizedBox(height: 8),
          if (registrations.isEmpty) Text('No registrations yet.'),
          for (var r in registrations)
            softCard(
              child: ListTile(
                isThreeLine: true,
                leading: roundIcon(activityIcon(r[2]), activityColor(r[2])),
                title: Text(r[2], style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(nameOfStudent(r[1]) + ' (ID ' + r[1] + ')\n' + r[3] + ' months × ' + r[4] + ' OMR'),
                trailing: Text(
                  r[5] + ' OMR',
                  style: TextStyle(fontWeight: FontWeight.bold, color: purple),
                ),
                onTap: () {
                  selectedRecord = r;
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => ActivityFormScreen()),
                  ).then((value) {
                    setState(() {});
                  });
                },
              ),
            ),
        ],
      ),
    );
  }
}

class ActivityFormScreen extends StatefulWidget {
  @override
  State<ActivityFormScreen> createState() => _ActivityFormScreenState();
}

class _ActivityFormScreenState extends State<ActivityFormScreen> {
  var idController = TextEditingController();
  var monthsController = TextEditingController();

  String chosenActivity = '';
  int price = 0;
  int total = 0;
  bool isNew = true;
  bool editing = true;
  bool idLocked = false;

  @override
  void initState() {
    super.initState();
    if (selectedRecord.isNotEmpty) {
      isNew = false;
      editing = false;
      idController.text = selectedRecord[1];
      chosenActivity = selectedRecord[2];
      monthsController.text = selectedRecord[3];
      price = priceOf(chosenActivity);
      total = price * int.parse(selectedRecord[3]);
    } else if (userRole == 'Parent') {
      idLocked = true;
      idController.text = openStudentId;
    }
  }

  String checkStudent() {
    String id = idController.text.trim();
    if (id == '') {
      return 'Enter the Student ID.';
    } else if (nameOfStudent(id) == '') {
      // DATABASE: the students come from SELECT * FROM students
      return 'No student has this Student ID.';
    }
    return '';
  }

  String checkMonths() {
    String monthsText = monthsController.text.trim();
    if (chosenActivity == '') {
      return 'Choose an activity first.';
    } else if (monthsText == '') {
      return 'Enter the number of months.';
    } else if (int.tryParse(monthsText) == null) {
      return 'Months must be a whole number.';
    } else if (int.parse(monthsText) < 1 || int.parse(monthsText) > 10) {
      return 'Months must be between 1 and 10.';
    }
    return '';
  }

  void calculate() {
    if (editing == false) {
      showMessage(context, 'Press Edit first.');
    } else if (checkMonths() != '') {
      showMessage(context, checkMonths());
    } else {
      int months = int.parse(monthsController.text.trim());
      setState(() {
        total = price * months;
      });
    }
  }

  void resetFields() {
    if (editing == false) {
      showMessage(context, 'Press Edit first.');
    } else {
      setState(() {
        if (!idLocked) {
          idController.clear();
        }
        monthsController.clear();
        chosenActivity = '';
        price = 0;
        total = 0;
      });
    }
  }

  void insertRecord() {
    if (checkStudent() != '') {
      showMessage(context, checkStudent());
    } else if (checkMonths() != '') {
      showMessage(context, checkMonths());
    } else {
      String studentId = idController.text.trim();
      int months = int.parse(monthsController.text.trim());
      int totalNow = price * months;


      var newRecord = [
        nextId.toString(),
        studentId,
        chosenActivity,
        months.toString(),
        price.toString(),
        totalNow.toString(),
      ];
      registrations.insert(0, newRecord);
      insertRegistration(newRecord);
      nextId = nextId + 1;

      showMessage(context, 'The registration was inserted.');
      setState(() {
        if (!idLocked) {
          idController.clear();
        }
        monthsController.clear();
        chosenActivity = '';
        price = 0;
        total = 0;
      });
    }
  }

  void updateRecord() {
    if (checkStudent() != '') {
      showMessage(context, checkStudent());
    } else if (checkMonths() != '') {
      showMessage(context, checkMonths());
    } else {
      String studentId = idController.text.trim();
      int months = int.parse(monthsController.text.trim());
      int totalNow = price * months;

      selectedRecord[1] = studentId;
      selectedRecord[2] = chosenActivity;
      selectedRecord[3] = months.toString();
      selectedRecord[4] = price.toString();
      selectedRecord[5] = totalNow.toString();
      updateRegistration(selectedRecord);

      setState(() {
        total = totalNow;
        editing = false;
      });
      showMessage(context, 'The registration was updated.');
    }
  }

  void askDelete() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Delete this registration?'),
        content: Text('It will be removed from the list.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
            },
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {

              deleteRegistration(selectedRecord);
              registrations.remove(selectedRecord);

              Navigator.pop(dialogContext);
              Navigator.pop(context);
            },
            child: Text('Delete'),
          ),
        ],
      ),
    );
  }

  Widget activityCard(String name) {
    Color cardColor = Colors.white;
    IconData cardIcon = Icons.circle_outlined;
    if (chosenActivity == name) {
      cardColor = Color(0xFFF1E4F3);
      cardIcon = Icons.check_circle;
    }

    return softCard(
      color: cardColor,
      child: ListTile(
        enabled: editing,
        leading: roundIcon(activityIcon(name), activityColor(name)),
        title: Text(name, style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${priceOf(name)} OMR per month'),
        trailing: Icon(cardIcon, color: purple),
        onTap: () {
          setState(() {
            chosenActivity = name;
            price = priceOf(name);
            total = 0;
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String pageName = 'Registration details';
    if (isNew) {
      pageName = 'New registration';
    }

    String priceText = '-';
    if (price > 0) {
      priceText = '$price OMR';
    }

    String totalText = '-';
    if (total > 0) {
      totalText = '$total OMR';
    }

    String editText = 'Edit';
    if (editing) {
      editText = 'Update';
    }

    return Scaffold(
      appBar: schoolBar(pageName),
      body: ListView(
        padding: EdgeInsets.all(20),
        children: [
          if (!editing)
            softCard(
              color: Color(0xFFFFF4D6),
              child: Padding(
                padding: EdgeInsets.all(12),
                child: Text('The fields are locked. Press Edit to change them.'),
              ),
            ),
          if (idLocked)
            Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text('Registration for $currentStudent', style: headingStyle),
            ),
          TextField(
            controller: idController,
            enabled: editing && !idLocked,
            keyboardType: TextInputType.number,
            onChanged: (text) {
              setState(() {});
            },
            decoration: InputDecoration(
              labelText: 'Student ID',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          if (nameOfStudent(idController.text.trim()) != '')
            Padding(
              padding: EdgeInsets.only(top: 6),
              child: Text('Student: ' + nameOfStudent(idController.text.trim())),
            ),
          SizedBox(height: 16),
          Text('Activity', style: headingStyle),
          for (var name in activityNames) activityCard(name),
          SizedBox(height: 8),
          softCard(
            child: ListTile(
              title: Text('Price per month'),
              trailing: Text(
                priceText,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
          SizedBox(height: 8),
          TextField(
            controller: monthsController,
            enabled: editing,
            keyboardType: TextInputType.number,
            onChanged: (text) {
              setState(() {
                total = 0;
              });
            },
            decoration: InputDecoration(
              labelText: 'Months (1 - 10)',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: purple,
              borderRadius: BorderRadius.circular(16),
            ),
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                Text('Total', style: TextStyle(color: Colors.white)),
                Text(
                  totalText,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(onPressed: calculate, child: Text('Calculate')),
              SizedBox(width: 10),
              ElevatedButton(onPressed: resetFields, child: Text('Reset')),
            ],
          ),
          SizedBox(height: 10),
          if (isNew)
            ElevatedButton(onPressed: insertRecord, child: Text('Insert')),
          if (!isNew)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () {
                    if (editing) {
                      updateRecord();
                    } else {
                      setState(() {
                        editing = true;
                      });
                    }
                  },
                  child: Text(editText),
                ),
                SizedBox(width: 10),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: askDelete,
                  child: Text('Delete'),
                ),
              ],
            ),
          SizedBox(height: 10),
          ElevatedButton(
            onPressed: () {
              Widget page = MyActivitiesScreen();
              if (userRole == 'Admin') {
                page = ReportScreen();
              }
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => page),
              );
            },
            child: Text('Report view'),
          ),
        ],
      ),
    );
  }
}

class MyActivitiesScreen extends StatefulWidget {
  @override
  State<MyActivitiesScreen> createState() => _MyActivitiesScreenState();
}

class _MyActivitiesScreenState extends State<MyActivitiesScreen> {
  void askDeleteMine(List<String> r) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Delete this registration?'),
        content: Text(r[2] + ' for $currentStudent will be removed.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
            },
            child: Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: red,
              foregroundColor: Colors.white,
            ),
            onPressed: () {

              deleteRegistration(r);
              registrations.remove(r);
              Navigator.pop(dialogContext);
              setState(() {});
            },
            child: Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    List<List<String>> mine = [];
    int allTotal = 0;
    for (var r in registrations) {
      if (r[1] == openStudentId) {
        mine.add(r);
        allTotal = allTotal + int.parse(r[5]);
      }
    }

    String countWord = 'registrations';
    if (mine.length == 1) {
      countWord = 'registration';
    }

    return Scaffold(
      appBar: schoolBar('Activities'),
      body: ListView(
        padding: EdgeInsets.all(12),
        children: [
          headerBox('Activities of', currentStudent, '${mine.length} $countWord, total $allTotal OMR'),
          SizedBox(height: 4),
          ElevatedButton(
            onPressed: () {
              selectedRecord = [];
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => ActivityFormScreen()),
              ).then((value) {
                setState(() {});
              });
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add),
                SizedBox(width: 8),
                Text('Register in an activity'),
              ],
            ),
          ),
          SizedBox(height: 8),
          if (mine.isEmpty) Text('No registrations yet.'),
          for (var r in mine)
            softCard(
              child: ListTile(
                leading: roundIcon(activityIcon(r[2]), activityColor(r[2])),
                title: Text(r[2], style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(r[3] + ' months × ' + r[4] + ' OMR'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      r[5] + ' OMR',
                      style: TextStyle(fontWeight: FontWeight.bold, color: purple),
                    ),
                    IconButton(
                      icon: Icon(Icons.delete, color: red),
                      onPressed: () {
                        askDeleteMine(r);
                      },
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
