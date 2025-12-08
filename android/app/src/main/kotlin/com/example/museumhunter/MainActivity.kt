package com.example.museumhunter

import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.view.WindowManager
import android.content.res.Configuration
import androidx.core.view.WindowCompat
import androidx.core.view.WindowInsetsControllerCompat
import io.flutter.embedding.android.FlutterActivity

class MainActivity: FlutterActivity() {
    
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        
        // Edge-to-edge 설정
        WindowCompat.setDecorFitsSystemWindows(window, false)
        
        // 상태바 스타일 설정
        setupStatusBarStyle()
    }
    
    override fun onConfigurationChanged(newConfig: Configuration) {
        super.onConfigurationChanged(newConfig)
        // 다크모드 변경 시 상태바 스타일 재설정
        setupStatusBarStyle()
    }
    
    private fun setupStatusBarStyle() {
        val windowInsetsController = WindowInsetsControllerCompat(window, window.decorView)
        
        // 현재 다크모드 상태 확인
        val isDarkMode = when (resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK) {
            Configuration.UI_MODE_NIGHT_YES -> true
            else -> false
        }
        
        // 상태바 투명하게 설정
        window.statusBarColor = android.graphics.Color.TRANSPARENT
        
        // 상태바 아이콘 색상 설정
        windowInsetsController.isAppearanceLightStatusBars = !isDarkMode
        
        // 네비게이션 바도 함께 설정
        window.navigationBarColor = android.graphics.Color.TRANSPARENT
        windowInsetsController.isAppearanceLightNavigationBars = !isDarkMode
    }
}
