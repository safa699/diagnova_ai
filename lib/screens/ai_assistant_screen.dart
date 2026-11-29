
import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_litert/flutter_litert.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:diagnova_ai/services/firebase_service.dart';

class AiAssistantScreen extends StatefulWidget {
  const AiAssistantScreen({super.key});

  @override
  State<AiAssistantScreen> createState() =>
      _AiAssistantScreenState();
}

class _AiAssistantScreenState
    extends State<AiAssistantScreen> {
  final TextEditingController messageController =
  TextEditingController();

  final ScrollController scrollController =
  ScrollController();

  final FirebaseService firebaseService =
  FirebaseService();

  Interpreter? interpreter;

  List<String> vocabulary = [];
  List<String> labels = [];

  Map<String, dynamic> chatbotResponses = {};

  bool isLoading = false;
  bool modelReady = false;
  String modelError = '';

  final List<Map<String, dynamic>> messages = [
    {
      'message':
      'Hello! I am Diagnova AI Health Assistant.',
      'isUser': false,
    },
    {
      'message':
      'You can ask me general health-related questions. '
          'How can I help you today?',
      'isUser': false,
    },
  ];

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>?
  chatHistorySubscription;

  final List<String> suggestions = [
    'Explain my symptoms',
    'Healthy lifestyle tips',
    'Common cold information',
  ];

  @override
  void initState() {
    super.initState();

    loadChatbotModel();
    loadChatHistory();
  }

  // ==========================================
  // LOAD OFFLINE CHATBOT MODEL
  // ==========================================

  Future<void> loadChatbotModel() async {
    try {
      debugPrint('Loading chatbot assets...');

      final vocabularyJson =
      await rootBundle.loadString(
        'assets/chatbot_vocab.json',
      );

      final labelsJson =
      await rootBundle.loadString(
        'assets/chatbot_labels.json',
      );

      final responsesJson =
      await rootBundle.loadString(
        'assets/chatbot_responses.json',
      );

      vocabulary = List<String>.from(
        jsonDecode(vocabularyJson),
      );

      labels = List<String>.from(
        jsonDecode(labelsJson),
      );

      final decodedResponses =
      jsonDecode(responsesJson);

      if (decodedResponses is Map) {
        chatbotResponses =
        Map<String, dynamic>.from(
          decodedResponses,
        );
      } else if (decodedResponses is List) {
        for (final item in decodedResponses) {
          if (item is Map) {
            final tag = item['tag']?.toString();

            if (tag != null) {
              chatbotResponses[tag] =
                  item['responses'] ??
                      item['response'] ??
                      [];
            }
          }
        }
      }

      debugPrint(
        'Vocabulary loaded: ${vocabulary.length}',
      );

      debugPrint(
        'Labels loaded: ${labels.length}',
      );

      interpreter = await Interpreter.fromAsset(
        'assets/chatbot_model.tflite',
      );

      if (!mounted) return;

      setState(() {
        modelReady = true;
        modelError = '';
      });

      debugPrint(
        'Chatbot TFLite model loaded successfully.',
      );
    } catch (error, stackTrace) {
      debugPrint(
        'Chatbot model loading error: $error',
      );

      debugPrint(
        'Chatbot loading stack trace: $stackTrace',
      );

      if (!mounted) return;

      setState(() {
        modelReady = false;
        modelError = error.toString();
      });
    }
  }

  // ==========================================
  // LOAD CHAT HISTORY FROM FIRESTORE
  // ==========================================

  void loadChatHistory() {
    try {
      chatHistorySubscription =
          firebaseService.getChatHistory().listen(
                (snapshot) {
              if (!mounted) return;

              final List<Map<String, dynamic>>
              loadedMessages = [];

              // Oldest message first
              for (final document
              in snapshot.docs.reversed) {
                final data = document.data();

                final userMessage =
                    data['userMessage']?.toString() ?? '';

                final botResponse =
                    data['botResponse']?.toString() ?? '';

                if (userMessage.isNotEmpty) {
                  loadedMessages.add({
                    'message': userMessage,
                    'isUser': true,
                  });
                }

                if (botResponse.isNotEmpty) {
                  loadedMessages.add({
                    'message': botResponse,
                    'isUser': false,
                  });
                }
              }

              setState(() {
                messages.clear();

                if (loadedMessages.isEmpty) {
                  messages.add({
                    'message':
                    'Hello! I am Diagnova AI Health Assistant.',
                    'isUser': false,
                  });

                  messages.add({
                    'message':
                    'You can ask me general health-related '
                        'questions. How can I help you today?',
                    'isUser': false,
                  });
                } else {
                  messages.addAll(loadedMessages);
                }
              });

              scrollToBottom();
            },
            onError: (error) {
              debugPrint(
                'Chat history loading error: $error',
              );
            },
          );
    } catch (error) {
      debugPrint(
        'Unable to load chat history: $error',
      );
    }
  }

  // ==========================================
  // CREATE BAG OF WORDS INPUT
  // ==========================================

  List<double> createInputVector(String text) {
    final words = RegExp(r'[a-z]+')
        .allMatches(text.toLowerCase())
        .map((match) => match.group(0)!)
        .toSet();

    return vocabulary.map((word) {
      return words.contains(word) ? 1.0 : 0.0;
    }).toList();
  }

  // ==========================================
  // OFFLINE CHATBOT PREDICTION
  // ==========================================

  String predictResponse(String text) {
    if (interpreter == null ||
        vocabulary.isEmpty ||
        labels.isEmpty) {
      return 'Chatbot model is not ready. '
          'Please try again.';
    }

    final inputVector = createInputVector(text);

    if (inputVector.isEmpty ||
        inputVector.every(
              (value) => value == 0.0,
        )) {
      return 'I could not understand your question. '
          'Please ask about common health topics, '
          'wellness, fever, cold, headache, or sleep.';
    }

    final input = [inputVector];

    final output = [
      List<double>.filled(labels.length, 0.0),
    ];

    interpreter!.run(input, output);

    final scores = output[0];

    int bestIndex = 0;
    double bestScore = scores[0];

    for (int i = 1; i < scores.length; i++) {
      if (scores[i] > bestScore) {
        bestScore = scores[i];
        bestIndex = i;
      }
    }

    // This is a classification score,
    // not medical confidence.
    if (bestScore < 0.45) {
      return 'I am not sure how to answer that. '
          'Please try asking in a different way.';
    }

    final predictedIntent = labels[bestIndex];

    final responseData =
    chatbotResponses[predictedIntent];

    List<dynamic> responseList = [];

    if (responseData is List) {
      responseList = responseData;
    } else if (responseData is String) {
      return responseData;
    } else if (responseData is Map) {
      final nestedResponses =
      responseData['responses'];

      if (nestedResponses is List) {
        responseList = nestedResponses;
      } else if (nestedResponses is String) {
        return nestedResponses;
      }
    }

    if (responseList.isEmpty) {
      return 'I can help with general health information. '
          'Please tell me more about your question.';
    }

    final random = Random();

    final selectedResponse =
    responseList[
    random.nextInt(responseList.length)
    ];

    return selectedResponse.toString();
  }

  // ==========================================
  // SEND MESSAGE AND SAVE TO FIREBASE
  // ==========================================

  Future<void> sendMessage([
    String? suggestion,
  ]) async {
    final text =
        suggestion ?? messageController.text.trim();

    if (text.isEmpty || isLoading) {
      return;
    }

    setState(() {
      messages.add({
        'message': text,
        'isUser': true,
      });

      isLoading = true;
    });

    messageController.clear();
    scrollToBottom();

    try {
      if (!modelReady || interpreter == null) {
        await loadChatbotModel();
      }

      if (!mounted) return;

      if (!modelReady || interpreter == null) {
        setState(() {
          messages.add({
            'message':
            'Chatbot model could not load.\n\n'
                'Error: $modelError',
            'isUser': false,
          });
        });

        return;
      }

      // Local TFLite prediction
      final botReply = predictResponse(text);

      if (!mounted) return;

      setState(() {
        messages.add({
          'message': botReply,
          'isUser': false,
        });
      });

      scrollToBottom();

      // Save chat to Firestore
      try {
        await firebaseService.saveChatMessage(
          userMessage: text,
          botResponse: botReply,
        );

        debugPrint(
          'Chat saved successfully in Firestore.',
        );
      } catch (firebaseError) {
        debugPrint(
          'Firestore saving error: $firebaseError',
        );
      }
    } catch (error) {
      debugPrint(
        'Local chatbot inference error: $error',
      );

      if (!mounted) return;

      setState(() {
        messages.add({
          'message':
          'Something went wrong while generating '
              'the response. Please try again.',
          'isUser': false,
        });
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });

        scrollToBottom();
      }
    }
  }

  // ==========================================
  // SCROLL TO LATEST MESSAGE
  // ==========================================

  void scrollToBottom() {
    Future.delayed(
      const Duration(milliseconds: 150),
          () {
        if (mounted &&
            scrollController.hasClients) {
          scrollController.animateTo(
            scrollController.position.maxScrollExtent,
            duration:
            const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      },
    );
  }

  @override
  void dispose() {
    chatHistorySubscription?.cancel();

    interpreter?.close();

    messageController.dispose();
    scrollController.dispose();

    super.dispose();
  }

  // ==========================================
  // MAIN UI
  // ==========================================

  @override
  Widget build(BuildContext context) {
    const teal = Color(0xFF087E8B);
    const navy = Color(0xFF102A43);
    const background = Color(0xFFF1F7F8);

    return Scaffold(
      backgroundColor: background,

      // ======================================
      // APP BAR
      // ======================================

      appBar: AppBar(
        backgroundColor: const Color(0xFFE6F3F2),
        foregroundColor: navy,
        elevation: 0,
        surfaceTintColor: Colors.transparent,

        title: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF13B8B0),
                    Color(0xFF087E8B),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius:
                BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: teal.withOpacity(0.18),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.smart_toy_rounded,
                color: Colors.white,
                size: 26,
              ),
            ),

            const SizedBox(width: 12),

            const Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  'Diagnova AI',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: navy,
                  ),
                ),

                SizedBox(height: 3),

                Text(
                  'Your Smart Health Assistant',
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFF66818C),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),

      // ======================================
      // GRADIENT BODY BACKGROUND
      // ======================================

      body: Container(
        width: double.infinity,

        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFE1F1EF),
              Color(0xFFF2F7F9),
              Color(0xFFE6EEF7),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),

        child: Column(
          children: [
            // ==================================
            // ASSISTANT INFORMATION
            // ==================================

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(15),

              decoration: const BoxDecoration(
                color: Color(0xFFEAF6F5),
                border: Border(
                  bottom: BorderSide(
                    color: Color(0xFFD8EBE9),
                  ),
                ),
              ),

              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD5EFEB),
                      borderRadius:
                      BorderRadius.circular(13),
                    ),
                    child: const Icon(
                      Icons.verified_user_outlined,
                      color: teal,
                      size: 21,
                    ),
                  ),

                  const SizedBox(width: 11),

                  const Expanded(
                    child: Text(
                      'Ask general health questions '
                          'and learn about wellness.',
                      style: TextStyle(
                        fontSize: 13,
                        color: navy,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ==================================
            // CHAT MESSAGES
            // ==================================

            Expanded(
              child: ListView.builder(
                controller: scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: messages.length,

                itemBuilder: (context, index) {
                  final message = messages[index];

                  final isUser =
                  message['isUser'] as bool;

                  return Align(
                    alignment: isUser
                        ? Alignment.centerRight
                        : Alignment.centerLeft,

                    child: Container(
                      constraints: BoxConstraints(
                        maxWidth:
                        MediaQuery.of(context)
                            .size
                            .width *
                            0.78,
                      ),

                      margin: const EdgeInsets.only(
                        bottom: 14,
                      ),

                      padding:
                      const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),

                      decoration: BoxDecoration(
                        color: isUser
                            ? teal
                            : const Color(0xFFFCFEFE),

                        borderRadius:
                        BorderRadius.only(
                          topLeft:
                          const Radius.circular(19),
                          topRight:
                          const Radius.circular(19),
                          bottomLeft:
                          Radius.circular(
                            isUser ? 19 : 5,
                          ),
                          bottomRight:
                          Radius.circular(
                            isUser ? 5 : 19,
                          ),
                        ),

                        border: isUser
                            ? null
                            : Border.all(
                          color:
                          const Color(0xFFE1EFEE),
                        ),

                        boxShadow: [
                          BoxShadow(
                            color: navy.withOpacity(
                              0.07,
                            ),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),

                      child: Text(
                        message['message'].toString(),

                        style: TextStyle(
                          fontSize: 14,
                          height: 1.55,
                          color: isUser
                              ? Colors.white
                              : navy,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // ==================================
            // LOADING INDICATOR
            // ==================================

            if (isLoading)
              Container(
                width: double.infinity,
                padding:
                const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),

                child: Row(
                  children: [
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child:
                      CircularProgressIndicator(
                        strokeWidth: 2,
                        color: teal,
                      ),
                    ),

                    const SizedBox(width: 10),

                    const Text(
                      'Diagnova AI is thinking...',
                      style: TextStyle(
                        color: navy,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

            // ==================================
            // MODEL LOADING ERROR
            // ==================================

            if (!modelReady && !isLoading)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),

                child: Text(
                  modelError.isEmpty
                      ? 'Loading offline chatbot...'
                      : 'MODEL ERROR:\n$modelError',

                  style: const TextStyle(
                    color: Colors.red,
                    fontSize: 11,
                  ),
                ),
              ),

            // ==================================
            // SUGGESTED QUESTIONS
            // ==================================

            Container(
              width: double.infinity,

              padding: const EdgeInsets.only(
                left: 14,
                right: 14,
                top: 10,
                bottom: 10,
              ),

              decoration: const BoxDecoration(
                color: Color(0xFFEAF4F4),
                border: Border(
                  top: BorderSide(
                    color: Color(0xFFD8EAE9),
                  ),
                ),
              ),

              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,

                children: [
                  const Text(
                    'Suggested Questions',

                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: navy,
                    ),
                  ),

                  const SizedBox(height: 9),

                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,

                    child: Row(
                      children: suggestions.map(
                            (suggestion) {
                          return Padding(
                            padding:
                            const EdgeInsets.only(
                              right: 8,
                            ),

                            child: ActionChip(
                              label: Text(suggestion),

                              backgroundColor:
                              const Color(0xFFFDFEFE),

                              side: const BorderSide(
                                color: Color(0xFFCEE4E2),
                              ),

                              shape:
                              RoundedRectangleBorder(
                                borderRadius:
                                BorderRadius.circular(
                                  20,
                                ),
                              ),

                              labelStyle:
                              const TextStyle(
                                color: teal,
                                fontSize: 12,
                                fontWeight:
                                FontWeight.w600,
                              ),

                              onPressed: isLoading
                                  ? null
                                  : () {
                                sendMessage(
                                  suggestion,
                                );
                              },
                            ),
                          );
                        },
                      ).toList(),
                    ),
                  ),
                ],
              ),
            ),

            // ==================================
            // MESSAGE INPUT
            // ==================================

            Container(
              padding:
              const EdgeInsets.fromLTRB(
                14,
                12,
                14,
                12,
              ),

              decoration: const BoxDecoration(
                color: Color(0xFFFDFEFE),

                border: Border(
                  top: BorderSide(
                    color: Color(0xFFD5E8E7),
                  ),
                ),
              ),

              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: messageController,

                      textCapitalization:
                      TextCapitalization.sentences,

                      minLines: 1,
                      maxLines: 4,

                      decoration: InputDecoration(
                        hintText:
                        'Ask a health question...',

                        hintStyle: const TextStyle(
                          color: Color(0xFF91A4AE),
                          fontSize: 13,
                        ),

                        filled: true,
                        fillColor: background,

                        contentPadding:
                        const EdgeInsets.symmetric(
                          horizontal: 17,
                          vertical: 14,
                        ),

                        border: OutlineInputBorder(
                          borderRadius:
                          BorderRadius.circular(25),
                          borderSide: BorderSide.none,
                        ),

                        enabledBorder:
                        OutlineInputBorder(
                          borderRadius:
                          BorderRadius.circular(25),
                          borderSide: BorderSide.none,
                        ),

                        focusedBorder:
                        OutlineInputBorder(
                          borderRadius:
                          BorderRadius.circular(25),
                          borderSide:
                          const BorderSide(
                            color: teal,
                            width: 1.3,
                          ),
                        ),
                      ),

                      onSubmitted: (_) {
                        sendMessage();
                      },
                    ),
                  ),

                  const SizedBox(width: 10),

                  Container(
                    width: 49,
                    height: 49,

                    decoration: BoxDecoration(
                      gradient:
                      const LinearGradient(
                        colors: [
                          Color(0xFF13B8B0),
                          Color(0xFF087E8B),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),

                      borderRadius:
                      BorderRadius.circular(16),

                      boxShadow: [
                        BoxShadow(
                          color: teal.withOpacity(0.2),
                          blurRadius: 9,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),

                    child: isLoading
                        ? const Center(
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child:
                        CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      ),
                    )
                        : IconButton(
                      onPressed: sendMessage,

                      icon: const Icon(
                        Icons.send_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ==================================
            // MEDICAL DISCLAIMER
            // ==================================

            Container(
              width: double.infinity,
              color: const Color(0xFFFDFEFE),

              padding: const EdgeInsets.only(
                bottom: 10,
                left: 12,
                right: 12,
                top: 2,
              ),

              child: const Text(
                'AI responses are educational and '
                    'are not a medical diagnosis.',

                textAlign: TextAlign.center,

                style: TextStyle(
                  fontSize: 10,
                  color: Color(0xFF8296A1),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
