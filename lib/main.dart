import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

void main() {
  runApp(MaterialApp(
    home: BookListScreen(),
  ));
}

class BookListScreen extends StatelessWidget {
  final List<Map<String, String>> books = [
    {
    	'title': 'Educated',
    	'author': 'Tara Westover',
    	'description': 'A memoir about a woman who grew up in a survivalist family in rural Idaho with no formal schooling, and how she eventually found her way to Cambridge University, at great personal cost.'
    },
    {
    	'title':'The Body',
    	'author':'Bill Bryson',
    	'description':'A  tour through the human body system by system, packed with surprising facts about how little we still understand about ourselves and how medicine came to be what it is today.',
    },
    {
    	'title':'The Devil in The White City',
    	'author':'Erik Larson',
    	'description':"Interweaves the true story of the 1893 Chicago World's Fair and its brilliant architect with the parallel story of a serial killer who used the fair to lure his victims."
    },
    {
    	'title':"Surely You are Joking Mister Feynman",
    	'author':'Richard Feynman',
    	'description':"A collection of anecdotes from the Nobel Prize-winning physicist's life, revealing a man who was as passionate about bongo drums, safecracking, and strip clubs as he was about quantum mechanics."
    },
    {
    	'title':'Bad Science',
    	'author':'Ben Goldacre',
    	'description':'A takedown of pseudoscience, quack medicine, and misleading statistics in media and advertising, written by a doctor who wants readers to think more critically about health claims.'
    },
    {
    	'title':'The Wright Brothers',
    	'author':'David McCullough',
    	'description':"A narrative account of Orville and Wilbur Wright's obsessive, years-long pursuit of powered flight, and the grit behind one of history's most consequential inventions."
    },
    {
    	'title':'Atomic Habits',
    	'author':'James Clear',
    	'description':'A practical guide to building good habits and breaking bad ones, centered on the idea that tiny 1% improvements compound into massive life changes over time.'
    },
    {
    	'title':'The Immortal Life of Henrietta Lacks',
    	'author':'Rebecca Skloot',
    	'description':'The story of a Black woman whose cancer cells were taken without her knowledge in 1951 and became one of the most important tools in medical history, while her family remained in poverty and obscurity.'
    },
    {
    	'title':'Thinking Fast and Slow',
    	'author':'Daniel Kahneman',
    	'description':' Explores the two systems of thought that drive our decisions: the fast, intuitive, emotional one and the slow, deliberate, logical one — and how the former leads us astray more than we think.'
    },
    {
    	'title':'Sapiens',
    	'author':'Yuval Noah Harari',
    	'description':'Traces the entire history of humanity from prehistoric hunter-gatherers to the modern age, arguing that what sets humans apart is our ability to believe in shared fictions like money, religion, and nations.'
    },
  ];

  BookListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Book List')),
      body: ListView.builder(
        itemCount: books.length,
        itemBuilder: (context, index) {
          return ListTile(
            title: Text(books[index]['title']!),
            subtitle: Text(books[index]['author']!),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => BookDetailScreen(
                    title: books[index]['title']!,
                    author: books[index]['author']!,
                    description: books[index]['description']!,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class BookDetailScreen extends StatelessWidget {
  final String title;
  final String author;
  final String description;

  const BookDetailScreen({super.key, required this.title, required this.author, required this.description});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Title: $title', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('Author: $author', style: TextStyle(fontSize: 18, fontStyle: FontStyle.italic)),
            SizedBox(height: 12),
            Text('Description:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            SizedBox(height: 6),
            Text(description, style: TextStyle(fontSize: 16)),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text('Back'),
            ),

             ElevatedButton(
               onPressed: () {
                 Navigator.push(context,
                   MaterialPageRoute(
                     builder: (context) => ReadingBookFile(
                      namaBuku: title,
                     ),
                   ),
                 );
               },
               child: Text('Read the book'),
             ),
          ],
        ),
      ),
    );
  }
}

class ReadingBookFile extends StatelessWidget {
  final String namaBuku;

  const ReadingBookFile({
    super.key,
    required this.namaBuku,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(namaBuku)),
      body: PDFPages(path: 'books/${namaBuku}.pdf'),
    );
  }
}

class PDFPages extends StatefulWidget {
  final String path;

  const PDFPages ({
    super.key,
    required this.path,
  });

  @override
  State<PDFPages> createState() => _PDFPagesStae();
}

class _PDFPagesStae extends State<PDFPages> {
  String? filePath;
  String? filename;
  bool isReady = false;
  
  @override
  void initState() {
    super.initState();
    _loadPdf();
  }

  Future<void> _loadPdf() async {
    final filename = widget.path.split('/').last;
    final byteData = await rootBundle.load(widget.path);
    print('DEBUG: ${widget.path}');
    final dir = await getApplicationDocumentsDirectory();
    print('DEBUG: ${dir.path}');
    final file = File('${dir.path}/${filename}.pdf');
    await file.writeAsBytes(byteData.buffer.asUint8List(), flush: true);
    print('DEBUG: ${file.path}');
    print('DEBUG: ${await file.exists()}');
    setState(() => filePath = file.path);
  }

  @override
  Widget build(BuildContext context) {
    if (filePath == null) {
        return const Center(child: CircularProgressIndicator()); // ← guard
    }
    return PDFView(
      filePath: filePath,
      enableSwipe: true,
        swipeHorizontal: false,
        autoSpacing: false,
        pageFling: false,
        backgroundColor: Colors.grey,
        onRender: (pages) => {
          setState(() {
            pages = pages;
            isReady = true;
          })
        },
      onError: (error) {
        print(error.toString());
      },
      onPageError: (page, error) {
        print('$page: ${error.toString()}');
      },
    );
  }
}