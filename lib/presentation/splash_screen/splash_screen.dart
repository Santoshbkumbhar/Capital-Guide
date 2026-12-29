// lib/presentation/splash_screen/splash_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';
import '../../core/app_export.dart';
import './widgets/animated_logo_widget.dart';
import './widgets/loading_indicator_widget.dart';
import './widgets/market_status_widget.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _backgroundController;
  late final Animation<Color?> _backgroundAnimation;

  String _loadingText = 'Preparing your experience...';
  bool _showRetryOption = false;
  bool _isInitializing = true;
  bool _hasInternetConnection = true;

  final List<String> _loadingSteps = [
    'Preparing your experience...',
    'Loading demo data...',
    'Finalizing setup...',
  ];

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _setupStatusBar();

    // DEFER heavy initialization until after the first frame is painted.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startInitialization();
    });
  }

  void _setupAnimations() {
    _backgroundController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    );

    _backgroundAnimation = ColorTween(
      begin: AppTheme.lightTheme.primaryColor,
      end: AppTheme.lightTheme.colorScheme.secondary,
    ).animate(
      CurvedAnimation(parent: _backgroundController, curve: Curves.easeInOut),
    );

    // Start animation but it's non-blocking
    _backgroundController.forward();
  }

  void _setupStatusBar() {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: AppTheme.lightTheme.primaryColor,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );
  }

  /// IMPORTANT: make sure this method does NOT run expensive CPU-bound work on the main thread.
  /// Long-running compute tasks should be offloaded via compute() or isolates.
  Future<void> _startInitialization() async {
    try {
      // lightweight staged loading UI
      for (final step in _loadingSteps) {
        if (!mounted) return;
        setState(() => _loadingText = step);
        // allow UI to update and show each step
        await Future.delayed(const Duration(milliseconds: 600));
      }


      // IMPORTANT: If you need to load heavy data (DB, network, parsing),
      // do that here but use compute() or stream it in small chunks so the UI stays responsive.

      if (!mounted) return;

      // small microtask to avoid frame jank when navigating
      Future.microtask(() {
        if (!mounted) return;
        Navigator.pushReplacementNamed(
          context,
          AppRoutes.authentication,
        );
      });
    } catch (e) {
      // fail gracefully
      if (!mounted) return;
      setState(() {
        _showRetryOption = true;
        _isInitializing = false;
        _loadingText = 'Failed to initialize. Please retry.';
      });
      // optional: log error to crash reporting
      // debugPrint('Splash init error: $e\n$st');
    }
  }

  void _retryInitialization() {
    setState(() {
      _showRetryOption = false;
      _isInitializing = true;
      _hasInternetConnection = true;
    });

    // run after frame to avoid blocking
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startInitialization();
    });
  }

  @override
  void dispose() {
    _backgroundController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ensure container uses scaffold background color (prevents white flash)
    final bgColor = Theme.of(context).scaffoldBackgroundColor;

    return Scaffold(
      backgroundColor: bgColor,
      body: AnimatedBuilder(
        animation: _backgroundAnimation,
        builder: (context, child) {
          return Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              // two-stop gradient that blends well with scaffoldBackgroundColor
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  _backgroundAnimation.value ??
                      AppTheme.lightTheme.primaryColor,
                  AppTheme.lightTheme.primaryColor.withValues(alpha: 0.85),
                ],
                stops: const [0.0, 1.0],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  SizedBox(height: 15.h),
                  const AnimatedLogoWidget(),
                  const Spacer(),
                  if (_isInitializing && !_showRetryOption) ...[
                    const MarketStatusWidget(), // your market widget should display immediately
                    SizedBox(height: 6.h),
                  ],
                  _showRetryOption
                      ? _buildRetrySection()
                      : _buildLoadingSection(),
                  SizedBox(height: 8.h),
                  _buildFooterInfo(),
                  SizedBox(height: 4.h),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLoadingSection() {
    return LoadingIndicatorWidget(loadingText: _loadingText);
  }

  Widget _buildRetrySection() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8.w),
      child: Column(
        children: [
          CustomIconWidget(
            iconName: !_hasInternetConnection ? 'wifi_off' : 'error_outline',
            color: Colors.white.withValues(alpha: 0.8),
            size: 12.w,
          ),
          SizedBox(height: 2.h),
          Text(
            _loadingText,
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 12.sp,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 3.h),
          ElevatedButton(
            onPressed: _retryInitialization,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white.withValues(alpha: 0.2),
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 1.5.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(2.w),
                side: BorderSide(
                  color: Colors.white.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomIconWidget(
                  iconName: 'refresh',
                  color: Colors.white,
                  size: 4.w,
                ),
                SizedBox(width: 2.w),
                Text(
                  'Retry',
                  style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooterInfo() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomIconWidget(
              iconName: 'verified',
              color: Colors.white.withValues(alpha: 0.7),
              size: 3.w,
            ),
            SizedBox(width: 1.w),
            Text(
              'SEBI Compliant',
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 9.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(width: 4.w),
            CustomIconWidget(
              iconName: 'security',
              color: Colors.white.withValues(alpha: 0.7),
              size: 3.w,
            ),
            SizedBox(width: 1.w),
            Text(
              'Bank Grade Security',
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 9.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        SizedBox(height: 1.h),
        Text(
          'Version 1.0.0 • Made in India',
          style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
            color: Colors.white.withValues(alpha: 0.6),
            fontSize: 8.sp,
          ),
        ),
      ],
    );
  }
}
