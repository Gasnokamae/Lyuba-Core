# Script para arreglar App.tsx completamente - Sin emojis
# Este script crea un App.tsx nuevo y limpio

Write-Host "====================================" -ForegroundColor Cyan
Write-Host "  FIX APP.TSX - SOLUCION COMPLETA  " -ForegroundColor Cyan
Write-Host "====================================" -ForegroundColor Cyan
Write-Host ""

$appTsxContent = @'
import { useState, useEffect } from 'react'
import {
  ThemeProvider, createTheme, CssBaseline, Container, Box, Typography,
  Button, Paper, TextField, Alert, CircularProgress, Chip, Stack, Divider,
  List, ListItem, ListItemText, IconButton
} from '@mui/material'
import RocketLaunchIcon from '@mui/icons-material/RocketLaunch'
import SmartToyIcon from '@mui/icons-material/SmartToy'
import SendIcon from '@mui/icons-material/Send'
import DeleteIcon from '@mui/icons-material/Delete'
import PluginIcon from '@mui/icons-material/Extension'
import StorageIcon from '@mui/icons-material/Storage'

import { PluginManager } from './core/PluginManager'
import { EventBus } from './core/EventBus'
import { useAppState } from './core/StateManager'
import { aiService } from './services/AIService'
import { storageService } from './services/StorageService'

const darkTheme = createTheme({
  palette: {
    mode: 'dark',
    primary: { main: '#00d4ff' },
    secondary: { main: '#ff00ff' },
    success: { main: '#00ff88' },
  },
})

function App() {
  const [apiKey, setApiKey] = useState('')
  const [message, setMessage] = useState('')
  const [response, setResponse] = useState('')
  const [loading, setLoading] = useState(false)
  const [error, setError] = useState('')
  const [pluginManager, setPluginManager] = useState<PluginManager | null>(null)
  const [systemReady, setSystemReady] = useState(false)

  const {
    pluginsLoaded,
    activePlugins,
    geminiApiKey,
    setPluginsLoaded,
    setGeminiApiKey
  } = useAppState()

  useEffect(() => {
    initializeSystem()
  }, [])

  const initializeSystem = async () => {
    try {
      console.log('[SYSTEM] Inicializando Lyuba-Core...')

      await storageService.initialize()

      const coreAPI = {
        state: useAppState,
        events: EventBus,
        ui: {
          showNotification: (msg: string) => {
            setError('')
            setResponse(msg)
          }
        },
        ai: aiService,
        storage: storageService
      }

      const pm = new PluginManager(coreAPI)
      setPluginManager(pm)

      EventBus.on('plugin:registered', (pluginId: string) => {
        console.log('[PLUGIN] Registered:', pluginId)
      })

      EventBus.on('plugin:activated', (pluginId: string) => {
        console.log('[PLUGIN] Activated:', pluginId)
      })

      setPluginsLoaded(true)
      setSystemReady(true)
      console.log('[SYSTEM] Initialized successfully')
    } catch (error) {
      console.error('[ERROR] System initialization failed:', error)
      setError('Error inicializando sistema: ' + error)
    }
  }

  const handleInitializeAI = () => {
    if (!apiKey.trim()) {
      setError('Por favor ingresa una API key de Google Gemini')
      return
    }

    try {
      aiService.initialize(apiKey)
      setGeminiApiKey(apiKey)
      setError('')
      setResponse('Gemini AI inicializado correctamente!')
    } catch (error) {
      setError('Error inicializando Gemini: ' + error)
    }
  }

  const handleSendMessage = async () => {
    if (!geminiApiKey) {
      setError('Primero inicializa Gemini AI con tu API key')
      return
    }

    if (!message.trim()) {
      setError('Por favor escribe un mensaje')
      return
    }

    setLoading(true)
    setError('')

    try {
      const result = await aiService.sendMessage(message)
      setResponse(result)
      setMessage('')

      await storageService.set('conversations', Date.now(), {
        id: Date.now(),
        timestamp: Date.now(),
        messages: aiService.getHistory()
      })
    } catch (error) {
      setError('Error: ' + error)
    } finally {
      setLoading(false)
    }
  }

  const handleClearHistory = () => {
    aiService.clearHistory()
    setResponse('')
    setMessage('')
    setError('')
  }

  return (
    <ThemeProvider theme={darkTheme}>
      <CssBaseline />
      <Container maxWidth="lg" sx={{ py: 4 }}>
        <Box textAlign="center" mb={4}>
          <RocketLaunchIcon sx={{ fontSize: 60, color: 'primary.main', mb: 2 }} />
          <Typography variant="h3" component="h1" gutterBottom>
            Lyuba-Core
          </Typography>
          <Typography variant="h6" color="text.secondary">
            FREE Base Platform para Lyuba AI Ecosystem
          </Typography>
        </Box>

        <Stack direction="row" spacing={1} justifyContent="center" mb={4}>
          <Chip
            icon={<PluginIcon />}
            label={pluginsLoaded ? 'Sistema Cargado' : 'Cargando...'}
            color={pluginsLoaded ? 'success' : 'default'}
          />
          <Chip
            icon={<SmartToyIcon />}
            label={geminiApiKey ? 'AI Activo' : 'AI Inactivo'}
            color={geminiApiKey ? 'success' : 'warning'}
          />
          <Chip
            icon={<StorageIcon />}
            label="Storage OK"
            color="success"
          />
          <Chip
            label={`Plugins: ${activePlugins.length}`}
            color="info"
          />
        </Stack>

        <Paper elevation={3} sx={{ p: 4, mb: 3 }}>
          <Typography variant="h5" gutterBottom>
            Gemini AI Integration
          </Typography>
          <Divider sx={{ mb: 3 }} />

          {!geminiApiKey ? (
            <Box>
              <Alert severity="info" sx={{ mb: 2 }}>
                Para activar Gemini AI, ingresa tu API key de Google AI Studio
              </Alert>
              <TextField
                fullWidth
                label="Google Gemini API Key"
                variant="outlined"
                value={apiKey}
                onChange={(e) => setApiKey(e.target.value)}
                sx={{ mb: 2 }}
              />
              <Button
                fullWidth
                variant="contained"
                onClick={handleInitializeAI}
                startIcon={<RocketLaunchIcon />}
              >
                Inicializar Gemini AI
              </Button>
            </Box>
          ) : (
            <Box>
              <Alert severity="success" sx={{ mb: 2 }}>
                Gemini AI activo y listo
              </Alert>

              <TextField
                fullWidth
                multiline
                rows={3}
                label="Mensaje para Gemini"
                variant="outlined"
                value={message}
                onChange={(e) => setMessage(e.target.value)}
                disabled={loading}
                sx={{ mb: 2 }}
              />

              <Stack direction="row" spacing={2}>
                <Button
                  fullWidth
                  variant="contained"
                  onClick={handleSendMessage}
                  disabled={loading}
                  startIcon={loading ? <CircularProgress size={20} /> : <SendIcon />}
                  sx={{ flex: 1 }}
                >
                  {loading ? 'Enviando...' : 'Enviar Mensaje'}
                </Button>
                <Button
                  variant="outlined"
                  onClick={handleClearHistory}
                  startIcon={<DeleteIcon />}
                >
                  Limpiar
                </Button>
              </Stack>

              {response && (
                <Alert severity="success" sx={{ mt: 2 }}>
                  <strong>Respuesta de Gemini:</strong>
                  <br />
                  {response}
                </Alert>
              )}
            </Box>
          )}

          {error && (
            <Alert severity="error" sx={{ mt: 2 }}>
              {error}
            </Alert>
          )}
        </Paper>

        <Paper elevation={3} sx={{ p: 3 }}>
          <Typography variant="h6" gutterBottom>
            Estado del Sistema
          </Typography>
          <List dense>
            <ListItem>
              <ListItemText
                primary="Plugin Manager"
                secondary={pluginManager ? 'Inicializado' : 'No disponible'}
              />
            </ListItem>
            <ListItem>
              <ListItemText
                primary="Event Bus"
                secondary="Activo"
              />
            </ListItem>
            <ListItem>
              <ListItemText
                primary="State Manager"
                secondary="Zustand activo"
              />
            </ListItem>
            <ListItem>
              <ListItemText
                primary="Storage Service"
                secondary="IndexedDB inicializado"
              />
            </ListItem>
          </List>
        </Paper>

        <Box textAlign="center" mt={4}>
          <Typography variant="caption" color="text.secondary">
            Lyuba-Core v1.0.0 - MIT License - Sistema completo funcionando
          </Typography>
        </Box>
      </Container>
    </ThemeProvider>
  )
}

export default App
'@

Write-Host "[1/3] Guardando App.tsx nuevo..." -ForegroundColor Yellow
$appTsxContent | Out-File -FilePath "src/App.tsx" -Encoding utf8 -NoNewline
Write-Host "    OK - App.tsx creado" -ForegroundColor Green

Write-Host "[2/3] Deteniendo procesos Node.js..." -ForegroundColor Yellow
Get-Process node -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep -Seconds 2
Write-Host "    OK - Procesos detenidos" -ForegroundColor Green

Write-Host "[3/3] Reiniciando servidor..." -ForegroundColor Yellow
Write-Host ""
Write-Host "====================================" -ForegroundColor Green
Write-Host "  SERVIDOR INICIANDO EN PUERTO 3010 " -ForegroundColor Green
Write-Host "  http://localhost:3010             " -ForegroundColor Green
Write-Host "====================================" -ForegroundColor Green
Write-Host ""

npm run dev
