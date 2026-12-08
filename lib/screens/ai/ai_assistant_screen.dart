
import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_litert/flutter_litert.dart';

import 'package:diagnova_ai/constants/app_colors.dart';
import 'package:diagnova_ai/services/firebase_service.dart';

class AiAssistantScreen extends StatefulWidget {
  const AiAssistantScreen({super.key});

  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey =
  GlobalKey<ScaffoldState>();

  final TextEditingController messageController =
  TextEditingController();

  final ScrollController scrollController =
  ScrollController();

  final FirebaseService firebaseService = FirebaseService();

  Interpreter? interpreter;

  List<String> vocabulary = [];
  List<String> labels = [];

  Map<String, dynamic> chatbotResponses = {};

  List<Map<String, dynamic>> messages = [];

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>?
  messageSubscription;

  String? currentConversationId;

  bool isLoading = false;
  bool modelReady = false;
  bool isLoadingMessages = false;

  String modelError = '';

  final List<String> suggestions = [
    'Explain my symptoms',
    'Healthy lifestyle tips',
    'Common cold information',
    'How can I improve my sleep?',
  ];

  @override
  void initState() {
    super.initState();

    messages = welcomeMessages();

    loadChatbotModel();
  }

  // =====================================================
  // DEFAULT WELCOME MESSAGE
  // =====================================================

  List<Map<String, dynamic>> welcomeMessages() {
    return [
      {
        'message': 'Hello! I am Diagnova AI Health Assistant.',
        'isUser': false,
      },
      {
        'message':
        'You can ask me general health-related questions. '
            'How can I help you today?',
        'isUser': false,
      },
    ];
  }

  // =====================================================
  // LOAD TFLITE MODEL
  // =====================================================

  Future<void> loadChatbotModel() async {
    try {
      final vocabularyJson = await rootBundle.loadString(
        'assets/chatbot_vocab.json',
      );

      final labelsJson = await rootBundle.loadString(
        'assets/chatbot_labels.json',
      );

      final responsesJson = await rootBundle.loadString(
        'assets/chatbot_responses.json',
      );

      vocabulary = List<String>.from(
        jsonDecode(vocabularyJson),
      );

      labels = List<String>.from(
        jsonDecode(labelsJson),
      );

      final decodedResponses = jsonDecode(responsesJson);

      if (decodedResponses is Map) {
        chatbotResponses =
        Map<String, dynamic>.from(decodedResponses);
      } else if (decodedResponses is List) {
        for (final item in decodedResponses) {
          if (item is Map) {
            final tag = item['tag']?.toString();

            if (tag != null) {
              chatbotResponses[tag] =
                  item['responses'] ?? item['response'] ?? [];
            }
          }
        }
      }

      final newInterpreter = await Interpreter.fromAsset(
        'assets/chatbot_model.tflite',
      );

      if (!mounted) {
        newInterpreter.close();
        return;
      }

      interpreter?.close();

      setState(() {
        interpreter = newInterpreter;
        modelReady = true;
        modelError = '';
      });

      debugPrint('TFLite model loaded successfully.');
      debugPrint('Vocabulary: ${vocabulary.length}');
      debugPrint('Labels: ${labels.length}');
    } catch (error, stackTrace) {
      debugPrint('TFLite loading error: $error');
      debugPrint('$stackTrace');

      if (!mounted) return;

      setState(() {
        modelReady = false;
        modelError = error.toString();
      });
    }
  }

  // =====================================================
  // CLOSE DRAWER ONLY
  // =====================================================

  void closeDrawerIfOpen() {
    if (_scaffoldKey.currentState?.isDrawerOpen == true) {
      _scaffoldKey.currentState?.closeDrawer();
    }
  }

  // =====================================================
  // NEW CHAT
  // =====================================================

  void startNewChat() {
    messageSubscription?.cancel();
    messageSubscription = null;

    if (!mounted) return;

    setState(() {
      currentConversationId = null;
      messages = welcomeMessages();
      isLoadingMessages = false;
    });

    closeDrawerIfOpen();

    scrollToBottom();
  }

  // =====================================================
  // OPEN PREVIOUS CONVERSATION
  // =====================================================

  void openConversation(String conversationId) {
    messageSubscription?.cancel();

    setState(() {
      currentConversationId = conversationId;
      messages = [];
      isLoadingMessages = true;
    });

    closeDrawerIfOpen();

    messageSubscription = firebaseService
        .getConversationMessages(conversationId)
        .listen(
          (snapshot) {
        if (!mounted ||
            currentConversationId != conversationId) {
          return;
        }

        final List<Map<String, dynamic>> loaded = [];

        for (final document in snapshot.docs) {
          final data = document.data();

          final userMessage =
              data['userMessage']?.toString() ?? '';

          final botResponse =
              data['botResponse']?.toString() ?? '';

          if (userMessage.isNotEmpty) {
            loaded.add({
              'message': userMessage,
              'isUser': true,
            });
          }

          if (botResponse.isNotEmpty) {
            loaded.add({
              'message': botResponse,
              'isUser': false,
            });
          }
        }

        if (!mounted) return;

        setState(() {
          messages = loaded.isEmpty
              ? welcomeMessages()
              : loaded;

          isLoadingMessages = false;
        });

        scrollToBottom();
      },
      onError: (error) {
        debugPrint('Conversation loading error: $error');

        if (!mounted) return;

        setState(() {
          isLoadingMessages = false;
        });
      },
    );
  }

  // =====================================================
  // DELETE CONVERSATION
  // =====================================================

  Future<void> deleteConversation(
      String conversationId,
      ) async {
    try {
      if (currentConversationId == conversationId) {
        messageSubscription?.cancel();
        messageSubscription = null;

        setState(() {
          currentConversationId = null;
          messages = welcomeMessages();
        });
      }

      await firebaseService.deleteConversation(
        conversationId,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Conversation deleted.'),
        ),
      );
    } catch (error) {
      debugPrint('Delete conversation error: $error');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to delete conversation.'),
        ),
      );
    }
  }

  // =====================================================
  // CREATE INPUT VECTOR
  // =====================================================

  List<double> createInputVector(String text) {
    final words = RegExp(r'[a-z]+')
        .allMatches(text.toLowerCase())
        .map((match) => match.group(0)!)
        .toSet();

    return vocabulary.map((word) {
      return words.contains(word) ? 1.0 : 0.0;
    }).toList();
  }

  // =====================================================
  // TFLITE PREDICTION
  // =====================================================

  String predictResponse(String text) {
    if (interpreter == null ||
        vocabulary.isEmpty ||
        labels.isEmpty) {
      return 'Chatbot model is not ready. Please try again.';
    }

    final inputVector = createInputVector(text);

    if (inputVector.isEmpty ||
        inputVector.every((value) => value == 0.0)) {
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

    // Classification threshold, not medical confidence.
    if (bestScore < 0.45) {
      return 'I am not sure how to answer that. '
          'Please try asking in a different way.';
    }

    final predictedIntent = labels[bestIndex];

    final responseData = chatbotResponses[predictedIntent];

    List<dynamic> responseList = [];

    if (responseData is List) {
      responseList = responseData;
    } else if (responseData is String) {
      return responseData;
    } else if (responseData is Map) {
      final nestedResponses = responseData['responses'];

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

    return responseList[
    random.nextInt(responseList.length)
    ].toString();
  }

  // =====================================================
  // SEND MESSAGE
  // =====================================================

  Future<void> sendMessage([String? suggestion]) async {
    final text =
    (suggestion ?? messageController.text).trim();

    if (text.isEmpty || isLoading) return;

    messageController.clear();

    setState(() {
      isLoading = true;
    });

    try {
      if (!modelReady || interpreter == null) {
        await loadChatbotModel();
      }

      if (!mounted) return;

      if (!modelReady || interpreter == null) {
        throw Exception(
          modelError.isEmpty
              ? 'Chatbot model could not load.'
              : modelError,
        );
      }

      // Local offline prediction.
      final botReply = predictResponse(text);

      // Create a new conversation when required.
      String? conversationId = currentConversationId;

      if (conversationId == null) {
        final title = text.length > 35
            ? '${text.substring(0, 35)}...'
            : text;

        conversationId = await firebaseService.createNewChat(
          title: title,
        );

        if (!mounted) return;

        setState(() {
          currentConversationId = conversationId;
        });

        // Listen to the newly created conversation.
        messageSubscription?.cancel();

        messageSubscription = firebaseService
            .getConversationMessages(conversationId)
            .listen(
              (snapshot) {
            if (!mounted ||
                currentConversationId != conversationId) {
              return;
            }

            final List<Map<String, dynamic>> loaded = [];

            for (final document in snapshot.docs) {
              final data = document.data();

              final userMessage =
                  data['userMessage']?.toString() ?? '';

              final botResponse =
                  data['botResponse']?.toString() ?? '';

              if (userMessage.isNotEmpty) {
                loaded.add({
                  'message': userMessage,
                  'isUser': true,
                });
              }

              if (botResponse.isNotEmpty) {
                loaded.add({
                  'message': botResponse,
                  'isUser': false,
                });
              }
            }

            if (!mounted) return;

            setState(() {
              messages = loaded.isEmpty
                  ? welcomeMessages()
                  : loaded;
            });

            scrollToBottom();
          },
          onError: (error) {
            debugPrint('Message stream error: $error');
          },
        );
      }

      // Save chat in Firebase.
      await firebaseService.saveChatMessage(
        conversationId: conversationId,
        userMessage: text,
        botResponse: botReply,
      );

      debugPrint('Chat saved successfully.');
    } catch (error, stackTrace) {
      debugPrint('Chat error: $error');
      debugPrint('$stackTrace');

      if (!mounted) return;

      setState(() {
        messages.add({
          'message': 'Something went wrong: $error',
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

  // =====================================================
  // SCROLL
  // =====================================================

  void scrollToBottom() {
    Future.delayed(
      const Duration(milliseconds: 200),
          () {
        if (!mounted || !scrollController.hasClients) {
          return;
        }

        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      },
    );
  }

  // =====================================================
  // SIDEBAR
  // =====================================================

  Widget buildSidebar() {
    return Drawer(
      backgroundColor: AppColors.drawerBackground,
      width: MediaQuery.of(context).size.width * 0.80,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(17),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          AppColors.tealLight,
                          AppColors.teal,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.smart_toy_rounded,
                      color: AppColors.white,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Diagnova AI',
                      style: TextStyle(
                        color: AppColors.navy,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: closeDrawerIfOpen,
                    icon: const Icon(
                      Icons.close,
                      color: AppColors.navy,
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
              ),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: startNewChat,
                  icon: const Icon(Icons.add),
                  label: const Text('New Chat'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.teal,
                    foregroundColor: AppColors.white,
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ),

            const Padding(
              padding: EdgeInsets.fromLTRB(18, 25, 18, 10),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'YOUR CONVERSATIONS',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),

            Expanded(
              child: StreamBuilder<
                  QuerySnapshot<Map<String, dynamic>>>(
                stream: firebaseService.getConversations(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(
                      child: Text(
                        'Unable to load conversations.',
                        style: TextStyle(
                          color: AppColors.navy,
                        ),
                      ),
                    );
                  }

                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.teal,
                      ),
                    );
                  }

                  final conversations =
                      snapshot.data?.docs ?? [];

                  if (conversations.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Text(
                          'No previous chats yet.\n'
                              'Start a new conversation!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.textLight,
                            height: 1.6,
                          ),
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                    ),
                    itemCount: conversations.length,
                    itemBuilder: (context, index) {
                      final document = conversations[index];
                      final data = document.data();

                      final id = document.id;

                      final title =
                          data['title']?.toString() ??
                              'New Conversation';

                      final selected =
                          currentConversationId == id;

                      return Container(
                        margin: const EdgeInsets.only(
                          bottom: 5,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.selectedChat
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          dense: true,
                          leading: const Icon(
                            Icons.chat_bubble_outline,
                            color: AppColors.teal,
                            size: 19,
                          ),
                          title: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.navy,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          onTap: () {
                            openConversation(id);
                          },
                          trailing: IconButton(
                            tooltip: 'Delete conversation',
                            icon: const Icon(
                              Icons.delete_outline,
                              size: 19,
                              color: AppColors.deleteColor,
                            ),
                            onPressed: () async {
                              final confirmed =
                              await showDialog<bool>(
                                context: context,
                                builder: (dialogContext) {
                                  return AlertDialog(
                                    title: const Text(
                                      'Delete conversation?',
                                    ),
                                    content: const Text(
                                      'This chat and its messages '
                                          'will be permanently deleted.',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(
                                            dialogContext,
                                            false,
                                          );
                                        },
                                        child: const Text('Cancel'),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(
                                            dialogContext,
                                            true,
                                          );
                                        },
                                        child: const Text(
                                          'Delete',
                                          style: TextStyle(
                                            color: AppColors.error,
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              );

                              if (confirmed == true) {
                                await deleteConversation(id);
                              }
                            },
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            const Divider(
              color: AppColors.dividerSoft,
            ),

            const Padding(
              padding: EdgeInsets.all(15),
              child: Row(
                children: [
                  Icon(
                    Icons.verified_user_outlined,
                    color: AppColors.teal,
                    size: 19,
                  ),
                  SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      'Your private health conversations',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.navy,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =====================================================
  // CHAT BUBBLE
  // =====================================================


  Widget buildMessageBubble(Map<String, dynamic> message) {
    final isUser = message['isUser'] == true;

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        mainAxisAlignment:
        isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            Container(
              height: 36,
              width: 36,
              decoration: BoxDecoration(
                color: AppColors.tealSurface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.softBorder,
                ),
              ),
              child: const Icon(
                Icons.smart_toy_rounded,
                color: AppColors.teal,
                size: 21,
              ),
            ),
            const SizedBox(width: 9),
          ],

          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.76,
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 13,
              ),
              decoration: BoxDecoration(
                gradient: isUser
                    ? const LinearGradient(
                  colors: [
                    AppColors.tealLight,
                    AppColors.teal,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
                    : null,
                color: isUser ? null : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(isUser ? 19 : 5),
                  topRight: const Radius.circular(19),
                  bottomLeft: const Radius.circular(19),
                  bottomRight: Radius.circular(isUser ? 5 : 19),
                ),
                border: isUser
                    ? null
                    : Border.all(
                  color: AppColors.chatBorder,
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.navy.withValues(alpha: 0.055),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!isUser) ...[
                    Row(
                      children: [
                        const Text(
                          'Diagnova AI',
                          style: TextStyle(
                            color: AppColors.teal,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.tealSurface,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'Assistant',
                            style: TextStyle(
                              color: AppColors.teal,
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 9),
                  ],

                  Text(
                    message['message']?.toString() ?? '',
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.6,
                      color: isUser ? Colors.white : AppColors.navy,
                    ),
                  ),

                  if (isUser) ...[
                    const SizedBox(height: 5),
                    const Align(
                      alignment: Alignment.centerRight,
                      child: Icon(
                        Icons.done_all_rounded,
                        color: Colors.white70,
                        size: 15,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          if (isUser) const SizedBox(width: 3),
        ],
      ),
    );
  }


  // =====================================================
  // DISPOSE
  // =====================================================

  @override
  void dispose() {
    messageSubscription?.cancel();
    interpreter?.close();
    messageController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  // =====================================================
  // MAIN UI
  // =====================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.background,
      drawer: buildSidebar(),

      appBar: AppBar(
        backgroundColor: AppColors.appBarSurface,
        foregroundColor: AppColors.navy,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: Builder(
          builder: (context) {
            return IconButton(
              tooltip: 'Chat history',
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
              icon: const Icon(Icons.menu_rounded),
            );
          },
        ),
        title: Row(
          children: [
            Container(
              width: 39,
              height: 39,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    AppColors.tealLight,
                    AppColors.teal,
                  ],
                ),
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(
                Icons.smart_toy_rounded,
                color: AppColors.white,
              ),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Diagnova AI',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.navy,
                  ),
                ),
                Text(
                  'Your Smart Health Assistant',
                  style: TextStyle(
                    fontSize: 10,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'New Chat',
            onPressed: isLoading ? null : startNewChat,
            icon: const Icon(
              Icons.add_circle_outline_rounded,
              color: AppColors.teal,
              size: 25,
            ),
          ),
          const SizedBox(width: 5),
        ],
      ),

      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.gradientStart,
              AppColors.gradientMiddle,
              AppColors.gradientEnd,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            // Assistant information
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(13),
              decoration: const BoxDecoration(
                color: AppColors.tealSurface,
                border: Border(
                  bottom: BorderSide(
                    color: AppColors.softBorder,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.assistantIconBackground,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.verified_user_outlined,
                      color: AppColors.teal,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Ask general health questions and learn '
                          'about wellness.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.navy,
                        height: 1.4,
                      ),
                    ),
                  ),
                  if (modelReady)
                    const Icon(
                      Icons.circle,
                      size: 9,
                      color: AppColors.successIndicator,
                    ),
                ],
              ),
            ),

            // Messages
            Expanded(
              child: isLoadingMessages
                  ? const Center(
                child: CircularProgressIndicator(
                  color: AppColors.teal,
                ),
              )
                  : ListView.builder(
                controller: scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  return buildMessageBubble(
                    messages[index],
                  );
                },
              ),
            ),

            if (isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 9,
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 17,
                      height: 17,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.teal,
                      ),
                    ),
                    SizedBox(width: 10),
                    Text(
                      'Diagnova AI is thinking...',
                      style: TextStyle(
                        color: AppColors.navy,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

            if (!modelReady && !isLoading)
              Padding(
                padding: const EdgeInsets.all(9),
                child: Text(
                  modelError.isEmpty
                      ? 'Loading offline chatbot...'
                      : 'MODEL ERROR: $modelError',
                  style: const TextStyle(
                    color: AppColors.error,
                    fontSize: 11,
                  ),
                ),
              ),

            // Suggestions
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
              decoration: const BoxDecoration(
                color: AppColors.drawerBackground,
                border: Border(
                  top: BorderSide(
                    color: AppColors.softBorder,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Suggested Questions',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: suggestions.map((suggestion) {
                        return Padding(
                          padding: const EdgeInsets.only(
                            right: 8,
                          ),
                          child: ActionChip(
                            label: Text(suggestion),
                            backgroundColor: AppColors.chatBubble,
                            side: const BorderSide(
                              color: AppColors.chipBorder,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                              BorderRadius.circular(20),
                            ),
                            labelStyle: const TextStyle(
                              color: AppColors.teal,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                            onPressed: isLoading
                                ? null
                                : () => sendMessage(suggestion),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),


// Message input
            Container(
              padding: const EdgeInsets.fromLTRB(13, 12, 13, 9),
              decoration: BoxDecoration(
                color: AppColors.chatBubble,
                border: const Border(
                  top: BorderSide(
                    color: AppColors.dividerSoft,
                    width: 1,
                  ),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.navy.withValues(alpha: 0.035),
                    blurRadius: 10,
                    offset: const Offset(0, -3),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: messageController,
                      textCapitalization: TextCapitalization.sentences,
                      minLines: 1,
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText: 'Ask a health question...',
                        hintStyle: const TextStyle(
                          color: AppColors.textHint,
                          fontSize: 13,
                        ),
                        prefixIcon: const Icon(
                          Icons.chat_outlined,
                          color: AppColors.teal,
                          size: 21,
                        ),
                        filled: true,
                        fillColor: AppColors.background,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 15,
                        ),

                        // Normal border
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(22),
                          borderSide: BorderSide(
                            color: AppColors.softBorder,
                            width: 1.2,
                          ),
                        ),

                        // Enabled border
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(22),
                          borderSide: BorderSide(
                            color: AppColors.softBorder,
                            width: 1.2,
                          ),
                        ),

                        // Focused border
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(22),
                          borderSide: const BorderSide(
                            color: AppColors.teal,
                            width: 1.7,
                          ),
                        ),

                        // Error border
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(22),
                          borderSide: const BorderSide(
                            color: AppColors.error,
                            width: 1.2,
                          ),
                        ),
                      ),
                      onSubmitted: (_) => sendMessage(),
                    ),
                  ),

                  const SizedBox(width: 10),

                  // Send button
                  Container(
                    width: 49,
                    height: 49,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          AppColors.tealLight,
                          AppColors.teal,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(17),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.teal.withValues(alpha: 0.22),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: isLoading
                        ? const Padding(
                      padding: EdgeInsets.all(13),
                      child: CircularProgressIndicator(
                        color: AppColors.white,
                        strokeWidth: 2,
                      ),
                    )
                        : IconButton(
                      onPressed: sendMessage,
                      tooltip: 'Send message',
                      icon: const Icon(
                        Icons.send_rounded,
                        color: AppColors.white,
                        size: 22,
                      ),
                    ),
                  ),
                ],
              ),
            ),


            // Medical disclaimer
            Container(
              width: double.infinity,
              color: AppColors.chatBubble,
              padding: const EdgeInsets.only(
                bottom: 10,
                left: 12,
                right: 12,
                top: 2,
              ),
              child: const Text(
                'AI responses are educational and are not '
                    'a medical diagnosis.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10,
                  color: AppColors.textDisclaimer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
