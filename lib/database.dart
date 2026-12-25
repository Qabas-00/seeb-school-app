
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'data.dart';

String baseUrl = 'http://10.0.2.2/abq/api.php';

bool dbReady = false;

Future<void> startDatabase() async {
  var response = await http
      .get(Uri.parse(baseUrl + '?action=load'))
      .timeout(Duration(seconds: 5));
  var data = jsonDecode(response.body);

  Map<String, List<List<String>>> tables = {};
  for (var name in tableColumns.keys) {
    List<String> columns = tableColumns[name] ?? [];
    List<List<String>> list = [];
    for (var row in data[name]) {
      List<String> one = [];
      for (var column in columns) {
        one.add(row[column].toString());
      }
      list.add(one);
    }
    tables[name] = list;
  }
  fillLists(tables);

  dbReady = true;
}

void send(String action, Map<String, String> values) {
  if (!dbReady) return;
  http.post(Uri.parse(baseUrl + '?action=' + action), body: values);
}

void insertAccount(List<String> a) {
  send('insert_account', {
    'email': a[0],
    'password': a[1],
    'name': a[2],
    'role': a[3],
    'student_ids': a[4],
  });
}

void updateChildren(String email, String studentIds) {
  send('update_children', {'email': email, 'student_ids': studentIds});
}

void insertRegistration(List<String> r) {
  send('insert_registration', {
    'id': r[0],
    'student_id': r[1],
    'activity': r[2],
    'months': r[3],
    'price': r[4],
    'total': r[5],
  });
}

void updateRegistration(List<String> r) {
  send('update_registration', {
    'id': r[0],
    'student_id': r[1],
    'activity': r[2],
    'months': r[3],
    'price': r[4],
    'total': r[5],
  });
}

void deleteRegistration(List<String> r) {
  send('delete_registration', {'id': r[0]});
}
