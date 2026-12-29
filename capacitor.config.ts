import type { CapacitorConfig } from '@capacitor/cli'

const config: CapacitorConfig = {
  appId: 'com.ceru.music.mobile',
  appName: '澜音',
  webDir: 'dist',
  // Capacitor's Java dispatcher logs methodData in debug builds, including secrets.
  // Application run logs remain available; disable only bridge/framework logging.
  loggingBehavior: 'none',
  android: {
    allowMixedContent: true,
    backgroundColor: '#eef7f3'
  },
  server: {
    androidScheme: 'https',
    // capacitor://localhost is NOT a secure context in WKWebView, so
    // crypto.subtle stays undefined and encrypted source plugins (NetEase,
    // lyrics/signature derivation) fail on iOS. https://localhost is secure.
    iosScheme: 'https'
  },
  plugins: {
    SplashScreen: {
      launchAutoHide: true,
      backgroundColor: '#eef7f3',
      showSpinner: false,
      androidScaleType: 'CENTER_CROP'
    }
  }
}

export default config
