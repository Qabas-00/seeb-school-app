import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'data.dart';
import 'database.dart';
import 'login.dart';
import 'admin.dart';

var purple = Color(0xFF662970);
var magenta = Color(0xFFB2275E);
var green = Color(0xFF6CA03F);
var teal = Color(0xFF4391A4);
var orange = Color(0xFFE8762D);
var red = Color(0xFFD32F2F);

String userRole = '';
String userEmail = '';
String userName = '';
String currentStudent = 'Salma';
String openStudentId = '';
List<String> myChildren = [];
String selectedSubject = '';
int selectedDay = 0;
List<String> selectedNews = [];
List<String> selectedRecord = [];

String adminEmail = 'admin@abq.edu.om';
String parentDomain = '@parents.abq.edu.om';

var dayNames = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday'];
var dayColors = [purple, magenta, green, teal, purple];

var subjectNames = ['Mathematics', 'Arabic', 'Science', 'English', 'Islamic Studies', 'Art', 'ICT', 'Music', 'Sport'];
var subjectColors = [
  purple,
  green,
  teal,
  Color(0xFF2F6FD6),
  Color(0xFF8D5A3B),
  orange,
  Color(0xFF546E7A),
  magenta,
  Color(0xFFC79A00),
];

Color subjectColor(String name) {
  for (int i = 0; i < subjectNames.length; i++) {
    if (subjectNames[i] == name) {
      return subjectColors[i];
    }
  }
  return Colors.grey;
}
var monthNames = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
var fullMonthNames = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
var weekDayNames = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

var newsColors = [green, teal, purple, orange];
var eventColors = [magenta, teal, purple, green, orange];

String mapLink = 'https://www.google.com/maps/search/?api=1&query=ABQ+Seeb+International+School+Al+Khoud+Seeb+Muscat+Oman';
var titleStyle = TextStyle(fontSize: 26, fontWeight: FontWeight.bold);
var headingStyle = TextStyle(
  fontSize: 20,
  fontWeight: FontWeight.bold,
  color: purple,
);

void main() {
  fillLists(seedTables());
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: AppBarTheme(
          backgroundColor: purple,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(18)),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: purple,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
      home: SplashScreen(),
    ),
  );
}

AppBar schoolBar(String page) {
  return AppBar(
    title: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Seeb International School', style: TextStyle(fontSize: 12)),
        Text(page, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ],
    ),
  );
}

Widget softCard({required Widget child, Color color = Colors.white, ShapeBorder? shape}) {
  return Card(
    elevation: 0,
    color: color,
    margin: EdgeInsets.all(4),
    shape: shape ??
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Color(0xFFE2E2E2)),
        ),
    child: child,
  );
}

Widget colorBox(Color color, String top, String big, String bottom) {
  return Container(
    width: double.infinity,
    margin: EdgeInsets.all(4),
    padding: EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(top, style: TextStyle(color: Colors.white)),
        Text(
          big,
          style: TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(bottom, style: TextStyle(color: Colors.white)),
      ],
    ),
  );
}

Widget headerBox(String top, String big, String bottom) {
  return softCard(
    color: Color(0xFFF7F1F8),
    child: Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(top, style: TextStyle(color: Colors.black54)),
          Text(big, style: TextStyle(color: purple, fontSize: 24, fontWeight: FontWeight.bold)),
          Text(bottom, style: TextStyle(color: Colors.black54)),
        ],
      ),
    ),
  );
}

Widget heading(String text) {
  return Padding(
    padding: EdgeInsets.fromLTRB(4, 12, 4, 4),
    child: Text(text, style: headingStyle),
  );
}

Widget roundIcon(IconData icon, Color color) {
  return CircleAvatar(
    backgroundColor: Color.lerp(color, Colors.white, 0.85)!,
    foregroundColor: color,
    child: Icon(icon),
  );
}

IconData activityIcon(String name) {
  if (name == 'Swimming') {
    return Icons.pool;
  }
  return Icons.sports_basketball;
}

Color activityColor(String name) {
  if (name == 'Swimming') {
    return teal;
  }
  return magenta;
}

void chooseStudent(String id) {
  openStudentId = id;
  currentStudent = nameOfStudent(id);
}

Color eventColor(int i) {
  return eventColors[i % eventColors.length];
}

Widget importantTag() {
  return Container(
    margin: EdgeInsets.only(bottom: 4),
    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: red,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.priority_high, size: 12, color: Colors.white),
        Text(
          'Important',
          style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
        ),
      ],
    ),
  );
}

Widget titleWithTag(String title, String important) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (important == 'yes') importantTag(),
      Text(title, style: TextStyle(fontSize: 16)),
    ],
  );
}

Widget dateBadge(String date, Color color) {
  int month = int.parse(date.substring(5, 7)) - 1;
  return Container(
    width: 52,
    padding: EdgeInsets.symmetric(vertical: 6),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          date.substring(8, 10),
          style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
        ),
        Text(monthNames[month], style: TextStyle(color: Colors.white, fontSize: 12)),
      ],
    ),
  );
}

Widget eventCard(int i) {
  var e = events[i];
  return softCard(
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          dateBadge(e[2], eventColor(i)),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                titleWithTag(e[0], e[4]),
                SizedBox(height: 4),
                Text(e[1], style: TextStyle(color: Colors.black54)),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

void showMessage(BuildContext context, String message) {
  showDialog(
    context: context,
    builder: (_) => AlertDialog(content: Text(message)),
  );
}

void logOut(BuildContext context) {
  showDialog(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text('Log out?'),
      content: Text('You will need to sign in again.'),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(dialogContext);
          },
          child: Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(dialogContext);
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => LoginScreen()),
            );
          },
          child: Text('Log out'),
        ),
      ],
    ),
  );
}

void closeApp(BuildContext context) {
  showDialog(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text('Close the application?'),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(dialogContext);
          },
          child: Text('No'),
        ),
        ElevatedButton(
          onPressed: () {
            SystemNavigator.pop();
          },
          child: Text('Yes, close'),
        ),
      ],
    ),
  );
}

class SplashScreen extends StatefulWidget {
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    startDatabase();
    Future.delayed(Duration(seconds: 10), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => LoginScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('images/abq-logo.png', width: 220),
            SizedBox(height: 20),
            Text(
              'Seeb International School',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            CircularProgressIndicator(color: purple),
          ],
        ),
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    var pages = [
      HomeScreen(),
      TimetableScreen(),
      GradesScreen(),
      NewsScreen(),
      MoreScreen(),
    ];

    return Scaffold(
      body: pages[tab],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: tab,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: purple,
        unselectedItemColor: Colors.grey,
        onTap: (i) {
          setState(() {
            tab = i;
          });
        },
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.schedule), label: 'Timetable'),
          BottomNavigationBarItem(icon: Icon(Icons.grade), label: 'Grades'),
          BottomNavigationBarItem(icon: Icon(Icons.newspaper), label: 'News'),
          BottomNavigationBarItem(icon: Icon(Icons.menu), label: 'More'),
        ],
      ),
    );
  }
}

int todayNumber() {
  int w = DateTime.now().weekday;
  if (w == 5 || w == 6) {
    return -1;
  }
  return w % 7;
}

int dateNumber(String date) {
  var parts = date.split(' ');
  int day = int.parse(parts[0]);
  int month = monthNames.indexOf(parts[1]) + 1;
  if (month < 8) {
    month = month + 12;
  }
  return month * 100 + day;
}

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Widget lessonRow(List<String> p) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: [
          Container(
            width: 5,
            height: 38,
            decoration: BoxDecoration(
              color: subjectColor(p[1]),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p[1], style: TextStyle(fontWeight: FontWeight.bold)),
                if (p[2] != '') Text(p[2], style: TextStyle(color: Colors.black54, fontSize: 12)),
              ],
            ),
          ),
          Text(p[0], style: TextStyle(color: Colors.black54, fontSize: 12)),
        ],
      ),
    );
  }

  Widget gradeCard(List<String> g) {
    String subject = g[0].split(' · ')[0];
    Color c = subjectColor(subject);
    return softCard(
      child: ListTile(
        leading: roundIcon(Icons.grade, c),
        title: Text(g[0], style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(g[1]),
        trailing: Text(g[2], style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: c)),
        onTap: () {
          selectedSubject = subject;
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => SubjectGradesScreen()),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String className = classOf(openStudentId);

    String switchText = 'Now: $currentStudent · ${myChildren.length} student';
    if (myChildren.length > 1) {
      switchText = switchText + 's';
    }

    int day = todayNumber();
    String dayTitle = '';
    if (day == -1) {
      day = 0;
      dayTitle = 'No school today · Sunday lessons';
    } else {
      dayTitle = 'Today · ' + dayNames[day];
    }
    var lessons = weekOf(openStudentId)[day];

    var latest = List<List<String>>.from(gradesOf(openStudentId));
    latest.sort((a, b) => dateNumber(b[1]).compareTo(dateNumber(a[1])));

    return Scaffold(
      appBar: schoolBar('Home'),
      body: ListView(
        padding: EdgeInsets.all(12),
        children: [
          headerBox('Hello', currentStudent, className),
          softCard(
            child: ListTile(
              leading: roundIcon(Icons.swap_horiz, teal),
              title: Text('Switch student', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(switchText),
              trailing: Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => SwitchStudentScreen()),
                ).then((value) {
                  setState(() {});
                });
              },
            ),
          ),

          heading(dayTitle),
          softCard(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 6),
              child: Column(
                children: [
                  if (lessons.isEmpty) Padding(padding: EdgeInsets.all(12), child: Text('No lessons.')),
                  for (var p in lessons) lessonRow(p),
                ],
              ),
            ),
          ),

          heading('Latest grades'),
          if (latest.isEmpty) Padding(padding: EdgeInsets.all(8), child: Text('No grades yet.')),
          for (int i = 0; i < latest.length && i < 4; i++) gradeCard(latest[i]),
        ],
      ),
    );
  }
}

class MoreScreen extends StatelessWidget {
  Widget moreRow(BuildContext context, String text, IconData icon, Color color, Widget screen) {
    return softCard(
      child: ListTile(
        leading: roundIcon(icon, color),
        title: Text(text, style: TextStyle(fontWeight: FontWeight.bold)),
        trailing: Icon(Icons.chevron_right),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => screen),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: schoolBar('More'),
      body: ListView(
        padding: EdgeInsets.all(12),
        children: [
          moreRow(context, 'Teacher feedback', Icons.chat, teal, FeedbackScreen()),
          moreRow(context, 'Activities', Icons.sports_basketball, magenta, MyActivitiesScreen()),
          moreRow(context, 'Student profile', Icons.person, teal, DetailsScreen()),
          moreRow(context, 'About the school', Icons.school, purple, AboutScreen()),
          softCard(
            child: ListTile(
              leading: roundIcon(Icons.logout, Colors.grey),
              title: Text('Log out', style: TextStyle(fontWeight: FontWeight.bold)),
              onTap: () {
                logOut(context);
              },
            ),
          ),
          softCard(
            child: ListTile(
              leading: roundIcon(Icons.close, Colors.grey),
              title: Text('Close', style: TextStyle(fontWeight: FontWeight.bold)),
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

class SwitchStudentScreen extends StatefulWidget {
  @override
  State<SwitchStudentScreen> createState() => _SwitchStudentScreenState();
}

class _SwitchStudentScreenState extends State<SwitchStudentScreen> {
  var idController = TextEditingController();
  var childColors = [purple, magenta, green, teal];

  void openChild(String id) {
    chooseStudent(id);
    Navigator.pop(context);
  }

  void addChild() {
    String id = idController.text.trim();
    if (id == '') {
      showMessage(context, 'Enter the Student ID.');
    } else if (nameOfStudent(id) == '') {
      showMessage(context, 'No student has this Student ID.');
    } else if (myChildren.contains(id)) {
      showMessage(context, 'This student is already in your list.');
    } else {
      myChildren.add(id);
      for (var a in accounts) {
        if (a[0] == userEmail) {
          a[4] = a[4] + ',' + id;
          updateChildren(a[0], a[4]);
        }
      }
      idController.clear();
      setState(() {});
      showMessage(context, nameOfStudent(id) + ' was added.');
    }
  }

  Widget childCard(int i) {
    String id = myChildren[i];
    String name = nameOfStudent(id);
    String subText = 'Student ID ' + id;
    Color cardColor = Colors.white;
    Widget mark = Icon(Icons.chevron_right);
    if (id == openStudentId) {
      subText = subText + ' · Open now';
      cardColor = Color(0xFFF3E8F5);
      mark = Icon(Icons.check_circle, color: green);
    }

    return softCard(
      color: cardColor,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: childColors[i % childColors.length],
          foregroundColor: Colors.white,
          child: Text(name.substring(0, 1)),
        ),
        title: Text(name, style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subText),
        trailing: mark,
        onTap: () {
          openChild(id);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: schoolBar('Switch student'),
      body: ListView(
        padding: EdgeInsets.all(12),
        children: [
          heading('Choose a student'),
          for (int i = 0; i < myChildren.length; i++) childCard(i),
          heading('Add another child'),
          Padding(
            padding: EdgeInsets.all(4),
            child: TextField(
              controller: idController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "Child's Student ID",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          SizedBox(height: 10),
          ElevatedButton(
            onPressed: () {
              addChild();
            },
            child: Text('Add child'),
          ),
        ],
      ),
    );
  }
}

class TimetableScreen extends StatelessWidget {
  Widget dayCard(BuildContext context, int day, List<List<List<String>>> week) {
    return softCard(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: dayColors[day],
          foregroundColor: Colors.white,
          child: Text(dayNames[day].substring(0, 3)),
        ),
        title: Text(dayNames[day], style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('First lesson: ' + week[day][0][1]),
        trailing: Icon(Icons.chevron_right),
        onTap: () {
          selectedDay = day;
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => DayScreen()),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    var week = weekOf(openStudentId);

    return Scaffold(
      appBar: schoolBar('Timetable'),
      body: ListView(
        padding: EdgeInsets.all(12),
        children: [
          heading('Choose a day'),
          dayCard(context, 0, week),
          dayCard(context, 1, week),
          dayCard(context, 2, week),
          dayCard(context, 3, week),
          dayCard(context, 4, week),
        ],
      ),
    );
  }
}

class DayScreen extends StatelessWidget {
  Widget periodCard(List<String> p) {
    Color cardColor = Colors.white;
    IconData cardIcon = Icons.menu_book;
    Color iconColor = subjectColor(p[1]);
    if (p[1] == 'Break') {
      cardColor = Color(0xFFFFF4D6);
      cardIcon = Icons.free_breakfast;
      iconColor = Color(0xFFE0A100);
    }

    return softCard(
      color: cardColor,
      child: ListTile(
        leading: roundIcon(cardIcon, iconColor),
        title: Text(p[1], style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(p[2]),
        trailing: Text(p[0]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    var week = weekOf(openStudentId);
    var periods = week[selectedDay];

    return Scaffold(
      appBar: schoolBar(dayNames[selectedDay] + '’s timetable'),
      body: ListView(
        padding: EdgeInsets.all(12),
        children: [
          for (var p in periods) periodCard(p),
        ],
      ),
    );
  }
}

class GradesScreen extends StatelessWidget {
  Widget subjectCard(BuildContext context, List<String> t, List<List<String>> grades) {
    Color c = subjectColor(t[0]);

    int count = 0;
    for (var g in grades) {
      if (g[0].split(' · ')[0] == t[0]) {
        count = count + 1;
      }
    }

    return softCard(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: c, width: 1.5),
      ),
      child: ListTile(
        contentPadding: EdgeInsets.fromLTRB(16, 8, 12, 8),
        leading: roundIcon(Icons.menu_book, c),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(t[0], style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Text(t[1], style: TextStyle(fontWeight: FontWeight.bold, color: c)),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$count grades'),
            SizedBox(height: 6),
            LinearProgressIndicator(
              value: int.parse(t[1].split(' ')[0]) / 100,
              minHeight: 8,
              color: c,
              backgroundColor: Color(0xFFEEEEEE),
            ),
          ],
        ),
        trailing: Icon(Icons.chevron_right),
        onTap: () {
          selectedSubject = t[0];
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => SubjectGradesScreen()),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    var totals = totalsOf(openStudentId);
    var grades = gradesOf(openStudentId);

    return Scaffold(
      appBar: schoolBar('Grades'),
      body: ListView(
        padding: EdgeInsets.all(12),
        children: [
          heading('Term 1 · $currentStudent'),
          Padding(
            padding: EdgeInsets.fromLTRB(4, 0, 4, 8),
            child: Text('Tap a subject to see its grades.'),
          ),
          for (var t in totals) subjectCard(context, t, grades),
        ],
      ),
    );
  }
}

class SubjectGradesScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    var totals = totalsOf(openStudentId);
    var grades = gradesOf(openStudentId);

    String total = '';
    for (var t in totals) {
      if (t[0] == selectedSubject) {
        total = t[1];
      }
    }
    Color c = subjectColor(selectedSubject);

    return Scaffold(
      appBar: schoolBar(selectedSubject),
      body: ListView(
        padding: EdgeInsets.all(12),
        children: [
          colorBox(c, 'Term 1 total', total, currentStudent),
          heading('Grades (newest first)'),
          for (var g in grades)
            if (g[0].split(' · ')[0] == selectedSubject)
              softCard(
                child: ListTile(
                  leading: roundIcon(Icons.assignment, c),
                  title: Text(g[0].split(' · ')[1]),
                  subtitle: Text(g[1]),
                  trailing: Text(g[2], style: TextStyle(fontWeight: FontWeight.bold, color: c)),
                ),
              ),
        ],
      ),
    );
  }
}

Color feedbackColor(String kind) {
  if (kind == 'Praise') {
    return green;
  } else if (kind == 'Note') {
    return teal;
  }
  return orange;
}

IconData feedbackIcon(String kind) {
  if (kind == 'Praise') {
    return Icons.thumb_up;
  } else if (kind == 'Note') {
    return Icons.info;
  }
  return Icons.trending_up;
}

Color feedbackBackground(String kind) {
  if (kind == 'Praise') {
    return Color(0xFFEEF6E8);
  } else if (kind == 'Note') {
    return Color(0xFFE8F2F5);
  }
  return Color(0xFFFDEFE4);
}

class FeedbackScreen extends StatelessWidget {
  Widget legend(String text, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(radius: 6, backgroundColor: color),
        SizedBox(width: 6),
        Text(text),
      ],
    );
  }

  Widget feedbackCard(List<String> f) {
    String kind = f[0].split(' · ')[0];
    String subject = f[0].split(' · ')[1];
    Color c = feedbackColor(kind);

    return softCard(
      color: feedbackBackground(kind),
      child: Padding(
        padding: EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            roundIcon(feedbackIcon(kind), c),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(kind, style: TextStyle(color: c, fontWeight: FontWeight.bold)),
                  Text(subject, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  Text(f[1], style: TextStyle(color: Colors.black54)),
                  SizedBox(height: 6),
                  Text(f[2]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    var notes = feedbackOf(openStudentId);

    return Scaffold(
      appBar: schoolBar('Teacher feedback'),
      body: ListView(
        padding: EdgeInsets.all(12),
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(4, 4, 4, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                legend('Praise', green),
                legend('Note', teal),
                legend('To improve', orange),
              ],
            ),
          ),
          for (var f in notes) feedbackCard(f),
        ],
      ),
    );
  }
}

class DetailsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    var details = detailsOf(openStudentId);

    return Scaffold(
      appBar: schoolBar('Student profile'),
      body: ListView(
        padding: EdgeInsets.all(12),
        children: [
          for (var d in details)
            softCard(
              child: ListTile(
                title: Text(d[0]),
                trailing: Text(d[1]),
              ),
            ),
        ],
      ),
    );
  }
}

class NewsScreen extends StatelessWidget {
  Widget newsCard(BuildContext context, List<String> n, int i) {
    Color c = newsColors[i % newsColors.length];
    IconData icon = Icons.newspaper;
    Color cardColor = Colors.white;
    if (n[3] == 'yes') {
      c = red;
      icon = Icons.priority_high;
      cardColor = Color(0xFFFDECEC);
    }

    return softCard(
      color: cardColor,
      child: ListTile(
        leading: roundIcon(icon, c),
        title: titleWithTag(n[0], n[3]),
        subtitle: Text(n[1]),
        trailing: Icon(Icons.chevron_right),
        onTap: () {
          selectedNews = n;
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => NewsDetailScreen()),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    var news = newsOf(openStudentId);

    return Scaffold(
      appBar: schoolBar('News and events'),
      body: ListView(
        padding: EdgeInsets.all(12),
        children: [
          heading('News'),
          for (int i = 0; i < news.length; i++) newsCard(context, news[i], i),
          heading('Calendar'),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => CalendarScreen()),
              );
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.calendar_month),
                SizedBox(width: 8),
                Text('Open calendar'),
              ],
            ),
          ),
          SizedBox(height: 8),
          for (int i = 0; i < events.length; i++) eventCard(i),
        ],
      ),
    );
  }
}

class NewsDetailScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: schoolBar('News'),
      body: ListView(
        padding: EdgeInsets.all(20),
        children: [
          if (selectedNews[3] == 'yes') Align(alignment: Alignment.centerLeft, child: importantTag()),
          Text(selectedNews[0], style: titleStyle),
          SizedBox(height: 6),
          Text(selectedNews[1]),
          SizedBox(height: 16),
          Text(selectedNews[2], style: TextStyle(fontSize: 16)),
        ],
      ),
    );
  }
}

class CalendarScreen extends StatefulWidget {
  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  int year = DateTime.now().year;
  int month = DateTime.now().month;

  void changeMonth(int step) {
    month = month + step;
    if (month > 12) {
      month = 1;
      year = year + 1;
    }
    if (month < 1) {
      month = 12;
      year = year - 1;
    }
    setState(() {});
  }

  bool dayInEvent(DateTime day, List<String> e) {
    DateTime first = DateTime.parse(e[2]);
    DateTime last = DateTime.parse(e[3]);
    return !day.isBefore(first) && !day.isAfter(last);
  }

  int eventOfDay(DateTime day) {
    for (int i = 0; i < events.length; i++) {
      if (dayInEvent(day, events[i])) {
        return i;
      }
    }
    return -1;
  }

  void showDay(DateTime day) {
    String found = '';
    for (var e in events) {
      if (dayInEvent(day, e)) {
        found = found + '- ' + e[0] + '\n';
      }
    }
    if (found == '') {
      found = 'No events on this day.';
    }
    showMessage(context, '${day.day}/${day.month}/${day.year}\n\n' + found);
  }

  Widget dayCell(int d) {
    DateTime day = DateTime(year, month, d);
    int e = eventOfDay(day);

    Color boxColor = Colors.white;
    Color textColor = Colors.black87;
    if (e != -1) {
      boxColor = eventColor(e);
      textColor = Colors.white;
    } else if (day.weekday == DateTime.friday || day.weekday == DateTime.saturday) {
      textColor = Colors.black38;
    }

    DateTime now = DateTime.now();
    Border ring = Border.all(color: Colors.transparent, width: 2);
    if (day.year == now.year && day.month == now.month && day.day == now.day) {
      ring = Border.all(color: purple, width: 2);
    }

    return GestureDetector(
      onTap: () {
        showDay(day);
      },
      child: Container(
        margin: EdgeInsets.all(3),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: boxColor,
          shape: BoxShape.circle,
          border: ring,
        ),
        child: Text(
          '$d',
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    int daysInMonth = DateTime(year, month + 1, 0).day;
    int emptyCells = DateTime(year, month, 1).weekday % 7;
    DateTime monthStart = DateTime(year, month, 1);
    DateTime monthEnd = DateTime(year, month, daysInMonth);

    List<int> monthEvents = [];
    for (int i = 0; i < events.length; i++) {
      DateTime first = DateTime.parse(events[i][2]);
      DateTime last = DateTime.parse(events[i][3]);
      if (!first.isAfter(monthEnd) && !last.isBefore(monthStart)) {
        monthEvents.add(i);
      }
    }

    return Scaffold(
      appBar: schoolBar('Calendar'),
      body: ListView(
        padding: EdgeInsets.all(12),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: Icon(Icons.chevron_left),
                onPressed: () {
                  changeMonth(-1);
                },
              ),
              Text('${fullMonthNames[month - 1]} $year', style: headingStyle),
              IconButton(
                icon: Icon(Icons.chevron_right),
                onPressed: () {
                  changeMonth(1);
                },
              ),
            ],
          ),

          Row(
            children: [
              for (var name in weekDayNames)
                Expanded(
                  child: Text(
                    name,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontWeight: FontWeight.bold, color: purple),
                  ),
                ),
            ],
          ),
          SizedBox(height: 4),

          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            children: [
              for (int i = 0; i < emptyCells; i++) SizedBox(),
              for (int d = 1; d <= daysInMonth; d++) dayCell(d),
            ],
          ),

          heading('Events in ${fullMonthNames[month - 1]}'),
          if (monthEvents.isEmpty) Text('No events in this month.'),
          for (int i in monthEvents) eventCard(i),
        ],
      ),
    );
  }
}

class AboutScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: schoolBar('About the school'),
      body: ListView(
        padding: EdgeInsets.all(20),
        children: [
          Image.asset('images/abq-logo.png', height: 120),
          SizedBox(height: 16),
          Text('Seeb International School', style: titleStyle),
          SizedBox(height: 16),
          softCard(
            child: ListTile(
              title: Text('Phone'),
              subtitle: Text('+968 24284800\n+968 24284888'),
            ),
          ),
          softCard(
            child: ListTile(
              title: Text('Email'),
              subtitle: Text('info@abqseeb.edu.om'),
            ),
          ),
          softCard(
            child: ListTile(
              title: Text('Address'),
              subtitle: Text('Al Khoud, Seeb, Muscat, Sultanate of Oman'),
            ),
          ),
          SizedBox(height: 8),
          GestureDetector(
            onTap: () {
              launchUrl(Uri.parse(mapLink), mode: LaunchMode.externalApplication);
            },
            child: Image.asset('images/seeb-map.png'),
          ),
          SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.open_in_new, size: 16, color: purple),
              SizedBox(width: 6),
              Text('Tap the map to open it in Google Maps.'),
            ],
          ),
        ],
      ),
    );
  }
}
