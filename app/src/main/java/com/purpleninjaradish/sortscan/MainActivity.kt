package com.purpleninjaradish.sortscan

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.viewModels
import com.purpleninjaradish.sortscan.ui.SortnScanApp
import com.purpleninjaradish.sortscan.ui.SortnScanTheme

class MainActivity : ComponentActivity() {
    private val viewModel: MainViewModel by viewModels()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent {
            SortnScanTheme {
                SortnScanApp(viewModel)
            }
        }
    }
}
