import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:confetti/confetti.dart';

import 'providers/story_provider.dart';
import 'widgets/shake_widget.dart';
import 'widgets/word_highlight_text.dart';
import 'widgets/settings_dialog.dart';
import 'widgets/confetti_overlay.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  runApp(
    ChangeNotifierProvider(
      create: (_) => StoryProvider(),
      child: const StoryBuddyApp(),
    ),
  );
}

class StoryBuddyApp extends StatelessWidget {
  const StoryBuddyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Peblo AI Story Buddy',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xff6A1BB9),
          primary: const Color(0xff6A1BB9),
          secondary: const Color(0xffFFB74D),
          surface: Colors.white,
        ),
        fontFamily: 'Outfit',
      ),
      home: const StoryScreen(),
    );
  }
}


class StoryScreen extends StatefulWidget {
  const StoryScreen({super.key});

  @override
  State<StoryScreen> createState() => _StoryScreenState();
}

class _StoryScreenState extends State<StoryScreen> {
  bool _wasActive = false;
  bool _canClickQuizButton = false;

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<StoryProvider>(context);

    final bool isActive = provider.quizState == QuizState.active;
    if (isActive && !_wasActive) {
      _wasActive = true;
      _canClickQuizButton = false;
      Future.microtask(() {
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) {
            setState(() {
              _canClickQuizButton = true;
            });
          }
        });
      });
    } else if (!isActive) {
      _wasActive = false;
      _canClickQuizButton = false;
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(
            color: Colors.grey.shade200,
            height: 1.0,
          ),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: const Color(0xffF0EDF7),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xffE0DBEC), width: 1.2),
              ),
              padding: const EdgeInsets.all(2),
              child: ClipOval(
                child: Image.asset(
                  "assets/pip_robot_idle.png",
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              "AI Story Buddy",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xff2b1b9a),
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
        actions: [
          
          GestureDetector(
            onDoubleTap: () {
              showDialog(
                context: context,
                builder: (context) => const SettingsDialog(),
              );
            },
            child: IconButton(
              icon: const Icon(
                Icons.account_circle,
                size: 34,
                color: Color(0xff2b1b9a),
              ),
              onPressed: () {}, 
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                
                if (provider.errorMessage.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.orange.shade300),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline, color: Colors.orange),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              provider.errorMessage,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.orange.shade900,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                
                Container(
                  width: 200,
                  height: 200,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xffE0E0E0), width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(8),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      )
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: ClipOval(
                      child: provider.quizState == QuizState.success
                          ? Image.asset(
                              "assets/pip_robot_happy.png",
                              fit: BoxFit.contain,
                            )
                          : Image.asset(
                              "assets/pip_robot_idle.png",
                              fit: BoxFit.contain,
                            ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: const Color(0xffF5F4F9),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xffE2DEEB), width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(6),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Align(
                        alignment: Alignment.topRight,
                        child: Icon(
                          Icons.menu_book_outlined,
                          color: Colors.black38,
                          size: 24,
                        ),
                      ),
                      const SizedBox(height: 8),
                      WordHighlightText(
                        text: provider.storyText,
                        highlightStart: provider.highlightStart,
                        highlightEnd: provider.highlightEnd,
                        style: const TextStyle(
                          fontSize: 19,
                          height: 1.5,
                          color: Color(0xff333333),
                          fontWeight: FontWeight.w500,
                        ),
                        highlightTextStyle: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                        highlightColor: const Color(0xff6A1BB9),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                
                _buildNarrationButton(context, provider),

                
                const SizedBox(height: 16),
                Visibility(
                  visible: provider.quizState == QuizState.active,
                  maintainSize: true,
                  maintainAnimation: true,
                  maintainState: true,
                  child: SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: ElevatedButton.icon(
                      onPressed: _canClickQuizButton
                          ? () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => const QuizScreen()),
                              );
                            }
                          : null,
                      icon: const Icon(Icons.arrow_circle_right_outlined, size: 26),
                      label: const Text(
                        "Go to Quiz",
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xffFFB74D),
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: const Color(0xffFFB74D).withAlpha(128),
                        disabledForegroundColor: Colors.white.withAlpha(128),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNarrationButton(BuildContext context, StoryProvider provider) {
    final bool isPreparing = provider.narrationState == NarrationState.preparing;
    final bool isPlaying = provider.narrationState == NarrationState.playing;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        onPressed: isPreparing
            ? null
            : () {
                if (isPlaying) {
                  provider.stopNarration();
                } else {
                  provider.startNarration();
                }
              },
        style: ElevatedButton.styleFrom(
          backgroundColor: isPlaying ? Colors.redAccent : const Color(0xff6A1BB9),
          foregroundColor: Colors.white,
          elevation: 4,
          shadowColor: (isPlaying ? Colors.redAccent : const Color(0xff6A1BB9)).withAlpha(102),
          disabledBackgroundColor: const Color(0xffE1D5F5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        child: isPreparing
            ? const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      color: Color(0xff6A1BB9),
                      strokeWidth: 3,
                    ),
                  ),
                  SizedBox(width: 14),
                  Text(
                    "Preparing Story...",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xff6A1BB9)),
                  ),
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(isPlaying ? Icons.stop_circle_outlined : Icons.volume_up, size: 26),
                  const SizedBox(width: 10),
                  Text(
                    isPlaying ? "Stop Narration" : "Read Me a Story",
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                  ),
                ],
              ),
      ),
    );
  }
}


class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late final ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<StoryProvider>(context);
    final quiz = provider.quiz;
    final bool isWrong = provider.quizState == QuizState.wrongAnswer;

    if (provider.quizState == QuizState.success) {
      _confettiController.play();
    } else {
      _confettiController.stop();
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(
            color: Colors.grey.shade200,
            height: 1.0,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xff2b1b9a)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "AI Quiz Time",
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xff2b1b9a),
            letterSpacing: 0.2,
          ),
        ),
      ),
      body: Stack(
        children: [
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
                child: ShakeWidget(
                  shake: isWrong,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        quiz.question,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xff333333),
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 28),
                      ...quiz.options.map((option) => Padding(
                            padding: const EdgeInsets.only(bottom: 16.0),
                            child: _buildOptionButton(context, provider, option),
                          )),
                    ],
                  ),
                ),
              ),
            ),
          ),
          ConfettiOverlay(controller: _confettiController),
        ],
      ),
    );
  }

  Widget _buildOptionButton(BuildContext context, StoryProvider provider, String option) {
    final bool isSelected = provider.selectedOption == option;
    final bool isWrong = provider.wrongOptions.contains(option);
    final bool isCorrect = provider.quizState == QuizState.success && provider.selectedOption == option;
    final bool isDisabled = provider.quizState == QuizState.success;

    Color cardBg = Colors.white;
    Color borderCol = const Color(0xffDCDCE6);
    Color textCol = const Color(0xff333333);

    Color circleBorderCol = const Color(0xffD2CEE2);
    Color circleBgCol = Colors.transparent;
    Widget? circleChild;

    if (isCorrect) {
      cardBg = const Color(0xffE8F5E9);
      borderCol = Colors.green.shade400;
      textCol = Colors.green.shade800;
      circleBorderCol = Colors.green;
      circleBgCol = Colors.green.shade100;
      circleChild = const Icon(Icons.check, color: Colors.green, size: 14);
    } else if (isWrong) {
      cardBg = const Color(0xffFFEBEE);
      borderCol = Colors.red.shade400;
      textCol = Colors.red.shade900;
      circleBorderCol = Colors.red;
      circleBgCol = Colors.red.shade100;
      circleChild = const Icon(Icons.close, color: Colors.red, size: 14);
    } else if (isSelected) {
      cardBg = const Color(0xffEDE7F6);
      borderCol = const Color(0xff6A1BB9);
      textCol = const Color(0xff6A1BB9);
      circleBorderCol = const Color(0xff6A1BB9);
      circleBgCol = const Color(0xffE1D5F5);
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      child: OutlinedButton(
        onPressed: isDisabled || isWrong
            ? null
            : () {
                provider.checkAnswer(option);
                if (option == provider.quiz.answer) {
                  
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (dialogContext) => SuccessDialog(parentContext: context),
                  );
                }
              },
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          backgroundColor: cardBg,
          foregroundColor: const Color(0xff6A1BB9),
          disabledBackgroundColor: isWrong ? cardBg : Colors.grey.shade50,
          side: BorderSide(
            color: borderCol,
            width: isSelected || isCorrect || isWrong ? 2.0 : 1.5,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: isSelected ? 1 : 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                option,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: isWrong
                      ? textCol
                      : (isDisabled ? (isCorrect ? textCol : Colors.grey.shade400) : textCol),
                ),
              ),
            ),
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: circleBorderCol,
                  width: 2.0,
                ),
                color: circleBgCol,
              ),
              child: circleChild != null ? Center(child: circleChild) : null,
            ),
          ],
        ),
      ),
    );
  }
}


class SuccessDialog extends StatelessWidget {
  final BuildContext parentContext;

  const SuccessDialog({super.key, required this.parentContext});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<StoryProvider>(context, listen: false);
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      title: const Center(
        child: Text(
          "🎉 Super Job!",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xff6A1BB9),
            fontSize: 24,
          ),
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xff6A1BB9).withAlpha(30),
                width: 2.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(8),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: ClipOval(
              child: Transform.translate(
                offset: const Offset(0, 24),
                child: Transform.scale(
                  scale: 2.2,
                  child: Image.asset(
                    "assets/pip_robot_happy.png",
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xffE8F5E9),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: Colors.green.shade300, width: 1.5),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle, color: Colors.green.shade700, size: 22),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    "Your answer is correct!",
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.green.shade800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            "You helped Pip find his shiny blue gear in the Whispering Woods!",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              color: Color(0xff555555),
              height: 1.4,
            ),
          ),
        ],
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        ElevatedButton.icon(
          onPressed: () {
            provider.resetQuiz();
            Navigator.pop(context); 
            Navigator.pop(parentContext); 
          },
          icon: const Icon(Icons.refresh),
          label: const Text(
            "Play Again",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xff6A1BB9),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
      ],
    );
  }
}