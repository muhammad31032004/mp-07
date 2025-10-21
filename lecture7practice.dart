//Muxammadxon Asrorov
//PU220071
//Lecture 7 Practice



import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    home: PostListScreen(),
  ));
}

//PART A, B, C 
class PostListScreen extends StatefulWidget {
  @override
  _PostListScreenState createState() => _PostListScreenState();
}

class _PostListScreenState extends State<PostListScreen> {
  List posts = [];
  bool isLoading = true;
  String? error;

  Future<void> fetchPosts() async {
    setState(() {
      isLoading = true;
      error = null;
    });
    try {
      final res = await http.get(Uri.parse('https://jsonplaceholder.typicode.com/posts'));
      if (res.statusCode == 200) {
        posts = jsonDecode(res.body);
      } else {
        error = "Failed to load posts. Code: ${res.statusCode}";
      }
    } catch (e) {
      error = "Error: $e";
    }
    setState(() => isLoading = false);
  }

  @override
  void initState() {
    super.initState();
    fetchPosts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Posts")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(error!, style: const TextStyle(color: Colors.red)),
                      const SizedBox(height: 10),
                      ElevatedButton(onPressed: fetchPosts, child: const Text("Retry"))
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: posts.length,
                  itemBuilder: (context, index) {
                    var post = posts[index];
                    return ListTile(
                      title: Text(post['title']),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PostDetailsScreen(post: post),
                          ),
                        );
                      },
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => PostFormScreen()));
        },
      ),
    );
  }
}

//DETAILS SCREEN 
class PostDetailsScreen extends StatelessWidget {
  final Map post;
  const PostDetailsScreen({required this.post});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Post Details")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(post['title'], style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Text(post['body']),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Back"),
          ),
        ]),
      ),
    );
  }
}

//PART D: POST REQUEST 
class PostFormScreen extends StatefulWidget {
  @override
  _PostFormScreenState createState() => _PostFormScreenState();
}

class _PostFormScreenState extends State<PostFormScreen> {
  final titleController = TextEditingController();
  final bodyController = TextEditingController();

  Future<void> submitPost() async {
    final title = titleController.text;
    final body = bodyController.text;
    final url = Uri.parse('https://reqres.in/api/posts');

    try {
      final response = await http.post(url, body: {'title': title, 'body': body});
      print("Response: ${response.body}");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Post submitted successfully.")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Submit Post")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(children: [
          TextField(controller: titleController, decoration: const InputDecoration(labelText: "Title")),
          TextField(controller: bodyController, decoration: const InputDecoration(labelText: "Body")),
          const SizedBox(height: 20),
          ElevatedButton(onPressed: submitPost, child: const Text("Submit")),
        ]),
      ),
    );
  }
}

//PART E: CURRENCY API
class CurrencyScreen extends StatefulWidget {
  @override
  _CurrencyScreenState createState() => _CurrencyScreenState();
}

class _CurrencyScreenState extends State<CurrencyScreen> {
  final dateController = TextEditingController();
  final codeController = TextEditingController();
  List currencies = [];
  bool loading = false;
  String? error;

  Future<void> fetchRates() async {
    String date = dateController.text.trim();
    String code = codeController.text.trim().toUpperCase();
    String url = 'https://cbu.uz/ru/arkhiv-kursov-valyut/json/';

    if (code.isNotEmpty && date.isNotEmpty) {
      url += '$code/$date/';
    } else if (date.isNotEmpty) {
      url += 'all/$date/';
    }

    setState(() {
      loading = true;
      error = null;
      currencies.clear();
    });

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        currencies = jsonDecode(response.body);
      } else {
        error = "Failed: ${response.statusCode}";
      }
    } catch (e) {
      error = "Error: $e";
    }

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Currency Rates")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          TextField(controller: dateController, decoration: const InputDecoration(labelText: "Date (YYYY-MM-DD)")),
          TextField(controller: codeController, decoration: const InputDecoration(labelText: "Currency Code (USD/RUB/all)")),
          const SizedBox(height: 10),
          ElevatedButton(onPressed: fetchRates, child: const Text("Fetch Rates")),
          const SizedBox(height: 10),
          if (loading) const CircularProgressIndicator(),
          if (error != null) Text(error!, style: const TextStyle(color: Colors.red)),
          Expanded(
            child: ListView.builder(
              itemCount: currencies.length,
              itemBuilder: (context, i) {
                var c = currencies[i];
                return ListTile(
                  title: Text("${c['CcyNm_UZ']} (${c['Ccy']})"),
                  subtitle: Text("Rate: ${c['Rate']} UZS"),
                );
              },
            ),
          ),
        ]),
      ),
    );
  }
}
