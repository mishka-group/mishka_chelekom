package com.example.mishka_mob

import android.app.Activity
import android.app.AlarmManager
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.pm.PackageManager
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.hardware.camera2.CameraCharacteristics
import android.hardware.camera2.CameraManager
import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioTrack
import android.media.MediaPlayer
import android.media.MediaRecorder
import android.net.Uri
import android.opengl.GLES30
import android.opengl.GLSurfaceView
import android.os.SystemClock
import android.speech.tts.TextToSpeech
import androidx.core.app.ActivityCompat
import androidx.core.app.NotificationCompat
import androidx.core.content.ContextCompat
import androidx.core.content.FileProvider
import android.util.Log
import android.media.AudioManager
import java.util.UUID
import java.io.ByteArrayOutputStream
import java.io.File
import java.lang.ref.WeakReference
import java.nio.ByteBuffer
import java.nio.ByteOrder
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.clickable
import androidx.compose.foundation.combinedClickable
import androidx.compose.foundation.gestures.awaitEachGesture
import androidx.compose.foundation.gestures.awaitFirstDown
import androidx.compose.ui.input.pointer.PointerEventPass
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.foundation.gestures.detectDragGestures
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size as ComposeSize
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.PathEffect
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.StrokeJoin
import androidx.compose.ui.graphics.drawscope.DrawScope
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.drawscope.Fill
import androidx.compose.ui.graphics.drawscope.drawIntoCanvas
import androidx.compose.ui.graphics.drawscope.clipRect
import androidx.compose.ui.graphics.drawscope.scale
import androidx.compose.material3.TextFieldDefaults
import androidx.compose.material3.LocalTextStyle
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.foundation.text.selection.LocalTextSelectionColors
import androidx.compose.foundation.text.selection.TextSelectionColors
import androidx.compose.runtime.compositionLocalOf
import androidx.compose.ui.text.TextRange
import androidx.compose.ui.text.input.TextFieldValue
import androidx.compose.ui.graphics.nativeCanvas
import androidx.compose.ui.graphics.toArgb
import android.graphics.Bitmap
import android.graphics.Paint
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.LazyListState
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.foundation.ScrollState
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.ui.layout.onGloballyPositioned
import androidx.compose.ui.layout.boundsInWindow
import androidx.compose.ui.layout.positionInWindow
import androidx.compose.ui.platform.testTag
import android.view.PixelCopy
import android.view.WindowManager
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import android.content.pm.ApplicationInfo
import android.os.Looper
import android.view.InputDevice
import android.view.KeyCharacterMap
import android.view.KeyEvent
import android.view.MotionEvent
import android.view.View
import androidx.compose.runtime.DisposableEffect
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.clipToBounds
import androidx.compose.ui.draw.drawWithContent
import androidx.compose.ui.draw.rotate
import androidx.compose.ui.focus.onFocusChanged
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalSoftwareKeyboardController
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.input.PasswordVisualTransformation
import androidx.compose.ui.text.input.VisualTransformation
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.filled.ArrowBack
import androidx.compose.material.icons.filled.ArrowForward
import androidx.compose.material.icons.filled.Check
import androidx.compose.material.icons.filled.ChevronLeft
import androidx.compose.material.icons.filled.ChevronRight
import androidx.compose.material.icons.filled.Close
import androidx.compose.material.icons.filled.Delete
import androidx.compose.material.icons.filled.Edit
import androidx.compose.material.icons.filled.Error
import androidx.compose.material.icons.filled.ExpandLess
import androidx.compose.material.icons.filled.ExpandMore
import androidx.compose.material.icons.filled.Favorite
import androidx.compose.material.icons.filled.FavoriteBorder
import androidx.compose.material.icons.filled.Home
import androidx.compose.material.icons.filled.Info
import androidx.compose.material.icons.filled.KeyboardArrowUp
import androidx.compose.material.icons.filled.Menu
import androidx.compose.material.icons.filled.MoreVert
import androidx.compose.material.icons.filled.Person
import androidx.compose.material.icons.filled.QuestionMark
import androidx.compose.material.icons.filled.Refresh
import androidx.compose.material.icons.filled.Remove
import androidx.compose.material.icons.filled.Search
import androidx.compose.material.icons.filled.Settings
import androidx.compose.material.icons.filled.Share
import androidx.compose.material.icons.filled.Star
import androidx.compose.material.icons.filled.StarBorder
import androidx.compose.material.icons.filled.History
import androidx.compose.material.icons.filled.List
import androidx.compose.material.icons.filled.QrCode
import androidx.compose.material.icons.filled.Link
import androidx.compose.material.icons.filled.AcUnit
import androidx.compose.material.icons.filled.Warning
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.DividerDefaults
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.RangeSlider
import androidx.compose.material3.Icon
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.NavigationBar
import androidx.compose.material3.NavigationBarItem
import androidx.compose.material3.Slider
import androidx.compose.material3.SliderDefaults
import androidx.compose.material3.Switch
import androidx.compose.material3.SwitchDefaults
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TextField
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.MutableState
import androidx.compose.runtime.State
import androidx.compose.runtime.derivedStateOf
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.setValue
import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.graphics.Typeface
import android.hardware.usb.UsbConstants
import android.hardware.usb.UsbDevice
import android.hardware.usb.UsbDeviceConnection
import android.hardware.usb.UsbEndpoint
import android.hardware.usb.UsbInterface
import android.hardware.usb.UsbManager
import android.os.Build
import android.view.HapticFeedbackConstants
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.atomic.AtomicBoolean
import java.util.concurrent.atomic.AtomicInteger
import javax.microedition.khronos.egl.EGLConfig
import javax.microedition.khronos.opengles.GL10
import org.json.JSONArray
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.TextUnit
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
// ── the `anchored` node type ──
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.safeDrawing
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.widthIn
import androidx.compose.ui.platform.LocalConfiguration
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.LocalLayoutDirection
import androidx.compose.ui.platform.LocalView
import androidx.compose.ui.unit.IntOffset
import androidx.compose.ui.unit.IntRect
import androidx.compose.ui.unit.IntSize
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.window.Popup
import androidx.compose.ui.window.PopupPositionProvider
import androidx.compose.ui.window.PopupProperties
import coil.compose.AsyncImage
import org.json.JSONObject
import androidx.camera.core.CameraSelector
import androidx.camera.core.Preview as CameraPreview
import androidx.camera.core.UseCase
import androidx.camera.lifecycle.ProcessCameraProvider
import androidx.camera.view.PreviewView
import androidx.compose.ui.viewinterop.AndroidView
import androidx.lifecycle.LifecycleOwner

/**
 * Bridge between the BEAM and Jetpack Compose.
 *
 * The BEAM calls setRootJson(json) (via mob_nif's set_root/1) whenever the
 * screen re-renders. MutableState triggers recomposition automatically —
 * no main-thread dispatch needed for state writes.
 *
 * Tap events: Compose onClick calls nativeSendTap(handle), which routes
 * to mob_send_tap() in mob_nif.c and sends {:tap, tag} to the registered PID.
 *
 * Holds the rendered tree and the nav transition to animate.
 *
 * navKey only increments on actual navigation transitions (push/pop/reset).
 * AnimatedContent in MainActivity animates between navKeys, not RootStates, so
 * that same-screen BEAM re-renders (transition == "none") recompose the existing
 * composable in place — no content swap, no focus loss, no keyboard dismissal —
 * and so that it holds nothing per render (see NavPage in MainActivity).
 */
data class RootState(
    val navKey: Int,
    val transition: String,
    val node: MobNode?,
    /**
     * Bumped once per push from the BEAM.
     *
     * Two things depend on it. `mutableStateOf` compares structurally and
     * `RootState`/`MobNode` are data classes, so re-rendering a tree that
     * happens to be identical would otherwise be swallowed before Compose ever
     * saw it. And a widget holding local editing state needs to know when the
     * BEAM has spoken, as distinct from a recomposition caused by its own
     * typing — the epoch is that signal.
     */
    val epoch: Int = 0,
)

/** The current [RootState.epoch], readable from any widget composable. */
val LocalRenderEpoch = compositionLocalOf { -1 }

object MobBridge {

    private val _rootState = mutableStateOf(RootState(0, "none", null))
    val rootState: State<RootState> get() = _rootState

    // Compose-observable theme palette pushed from `Mob.Theme.set/1` via
    // `:mob_nif.set_theme/1`. Null until the BEAM side calls Mob.Theme.set
    // for the first time; the MaterialTheme wrapper in MainActivity reads
    // this and falls back to a sensible default while it's still null.
    // Keys are the semantic token strings (`"primary"`, `"on_surface"`,
    // `"surface_raised"`, `"muted"`, …) — the same names mob's renderer
    // uses on the Elixir side. Values are ARGB longs already resolved
    // through theme.color_map / Mob.Renderer.colors so MaterialTheme can
    // call `Color(it)` directly.
    private val _themeColors = mutableStateOf<Map<String, Long>?>(null)
    val themeColors: State<Map<String, Long>?> get() = _themeColors

    /** Called from mob_nif.zig (nif_set_theme) whenever `Mob.Theme.set/1`
     *  runs on the BEAM side. The JSON is the resolved-token map: atom
     *  names → ARGB ints (e.g. `{"primary":4286331629,"surface":...}`).
     *  The Compose-state write hops to the main thread so recomposition
     *  fires safely. */
    @JvmStatic
    fun setTheme(json: String) {
        try {
            val obj = JSONObject(json)
            val map = mutableMapOf<String, Long>()
            val keys = obj.keys()
            while (keys.hasNext()) {
                val key = keys.next()
                val value = obj.opt(key)
                if (value is Number) map[key] = value.toLong()
            }
            android.os.Handler(android.os.Looper.getMainLooper()).post {
                _themeColors.value = map
            }
        } catch (e: Exception) {
            android.util.Log.w("MobBridge", "setTheme failed: ${e.message}")
        }
    }

    // Persists LazyListState across re-renders so scroll position survives data
    // updates. Keyed by the on_end_reached handle integer, which is stable within
    // a screen (same render-order index after each clear_taps). Cleared on
    // navigation transitions (push/pop/reset) where the list is genuinely new.
    private val lazyListStates = mutableMapOf<Int, LazyListState>()

    fun getOrCreateLazyListState(handle: Int): LazyListState =
        lazyListStates.getOrPut(handle) { LazyListState() }

    // A list that names itself with :id keeps its scroll position ACROSS
    // navigation. The handle-keyed map above is cleared on every push/pop
    // because a handle is a render-order integer another screen's list can
    // reuse; an :id is the screen's own name and cannot collide, so a reader
    // coming back to Home lands where they left.
    private val namedListStates = mutableMapOf<String, LazyListState>()

    fun getOrCreateNamedListState(id: String): LazyListState =
        namedListStates.getOrPut(id) { LazyListState() }

    // ── Test harness: id-addressable scroll registry + in-process capture ──────
    //
    // Gives a remotely-connected agent (Mob.Test.screenshot/scroll_info/scroll_to)
    // pixels and deterministic scroll over Erlang dist, with no adb/xcrun. A
    // ScrollHandle carries whichever Compose scroll state backs the node plus its
    // measured viewport; the :scroll / lazy-list composables register themselves
    // here by their :id prop.
    class ScrollHandle {
        var scrollState: ScrollState? = null // pixel-precise vertical/horizontal scroll
        var lazyState: LazyListState? = null // item-indexed list
        var viewportW: Int = 0 // measured viewport width in px (for ScrollState kind)
        var viewportH: Int = 0 // measured viewport height in px (for ScrollState kind)
        var horizontal: Boolean = false
    }

    // Concurrent: written from the Compose main thread (registration), read from
    // the NIF/binder thread (scrollInfo/scrollTo). computeIfAbsent keeps creation
    // atomic so a registration race can't drop a handle.
    private val scrollHandlesById = ConcurrentHashMap<String, ScrollHandle>()
    private val mainScope = CoroutineScope(Dispatchers.Main)

    fun scrollHandle(id: String): ScrollHandle =
        scrollHandlesById.computeIfAbsent(id) { ScrollHandle() }

    // ── Element frame registry (positions without a screenshot) ────────────────
    //
    // Any rendered node with an :id gets a frameTrackingModifier that records its
    // window bounds (px) here and tags it with a Compose testTag. elementFrames()
    // returns them in dp so an agent can locate/drive elements by id over dist
    // with no image bytes. Populated by RenderNodeInner.
    //
    // Concurrent: written from the Compose main thread (onGloballyPositioned),
    // iterated from the NIF/binder thread (elementFrames). ConcurrentHashMap's
    // weakly-consistent iteration can't throw ConcurrentModificationException.
    private val elementFramesById = ConcurrentHashMap<String, FloatArray>()

    // The View each frame was measured in, so the window offset can be resolved
    // when the table is READ rather than when the frame was recorded. See
    // frameTrackingModifier.
    private val elementViewsById = ConcurrentHashMap<String, WeakReference<android.view.View>>()

    /**
     * Drops every registry entry that belongs to a composition. Called from
     * MainActivity.onCreate, on the main thread, before setContent.
     *
     * LazyListState and ScrollState are bound to the composition and the layout nodes
     * that created them, but these registries are process-global and the BEAM outlives
     * the Activity — so without this a relaunched Activity composes against holders
     * belonging to a disposed one. `lazyListStates` makes it likelier still: its key is
     * only "stable within a screen", so the same handle names a different list once the
     * screen changes.
     */
    @JvmStatic
    fun releaseCompositionState() {
        lazyListStates.clear()
        scrollHandlesById.clear()
        elementFramesById.clear()
        elementViewsById.clear()
        elementOwnersById.clear()
    }

    fun recordElementFrame(id: String, x: Float, y: Float, w: Float, h: Float) {
        elementFramesById[id] = floatArrayOf(x, y, w, h)
    }

    // boundsInWindow() is relative to the window the node is composed in. Inside
    // an `anchored` panel that is the POPUP's own window, so every id'd node in
    // a panel reports ~(0,0,w,h) and Mob.Test.element_frames — the
    // screenshot-free position read — would be silently wrong.
    //
    // The window offset is recorded as a VIEW here and resolved in
    // elementFrames(), not baked in now. A popup's content lays out once, inside
    // a window the position provider then MOVES, and the page can scroll under
    // it afterwards — neither re-fires onGloballyPositioned, so an offset
    // captured here goes stale by exactly the distance the window travelled.
    // (Measured: a panel reading ~94dp above where it was drawn.)
    //
    // For the main composition the offset is (0,0) at every moment, so existing
    // frames are unchanged.
    //
    // A frame outlives the node that wrote it unless something removes it, and a
    // test that asks "is the panel gone?" of the frame table would read the last
    // place the panel was. So the node removes its own entry when it leaves the
    // composition. Only the instance that wrote the entry may remove it: a node
    // handing its id to a successor in the same pass (a list reorder, a slot
    // reused for a different node with the same id) must not erase the successor's
    // frame, which will not be written again until it next moves.
    private val elementOwnersById = ConcurrentHashMap<String, Any>()

    // The order each window's root view was first seen, as a stand-in for
    // z-order: a popup opened later is drawn over one opened earlier. Touched on
    // the main thread only (written from onGloballyPositioned, read by the
    // synthetic-touch router, which runs on the main thread too).
    private val windowFirstSeen = java.util.WeakHashMap<View, Long>()
    private var windowSeq = 0L

    @Composable
    fun frameTrackingModifier(id: String): Modifier {
        val view = LocalView.current
        val owner = remember { Any() }
        DisposableEffect(id, owner) {
            onDispose {
                if (elementOwnersById.remove(id, owner)) {
                    elementFramesById.remove(id)
                    elementViewsById.remove(id)
                }
            }
        }
        return Modifier
            .testTag(id)
            .onGloballyPositioned { c ->
                elementOwnersById[id] = owner
                val root = view.rootView
                if (!windowFirstSeen.containsKey(root)) windowFirstSeen[root] = ++windowSeq
                // positionInWindow + size, NOT boundsInWindow: the latter is
                // CLIPPED to the window, so a panel taller than its popup's
                // visible area reported a sliver of its real height (measured:
                // 24dp for a 213dp panel) while its position was computed from
                // the true size. Every geometric comparison then disagreed with
                // what was on screen.
                val p = c.positionInWindow()
                elementViewsById[id] = WeakReference(view)
                recordElementFrame(
                    id,
                    p.x,
                    p.y,
                    c.size.width.toFloat(),
                    c.size.height.toFloat(),
                )
            }
    }

    /** JSON {id:[x,y,w,h], ...} in dp (matches screenInfo / tap_xy units). */
    @JvmStatic
    fun elementFrames(): String {
        val density = activityRef?.get()?.resources?.displayMetrics?.density ?: 1f
        val root = activityRef?.get()?.findViewById<android.view.View>(android.R.id.content)
        val base = IntArray(2).also { root?.getLocationOnScreen(it) }
        val o = JSONObject()
        for ((id, f) in elementFramesById) {
            // Resolve the recording window's offset NOW: a popup window moves
            // after its content is laid out, and the page scrolls under it.
            val view = elementViewsById[id]?.get()
            var dx = 0f
            var dy = 0f
            if (view != null && view !== root) {
                val here = IntArray(2).also { view.getLocationOnScreen(it) }
                dx = (here[0] - base[0]).toFloat()
                dy = (here[1] - base[1]).toFloat()
            }
            val arr = org.json.JSONArray()
            arr.put(((f[0] + dx) / density).toDouble())
            arr.put(((f[1] + dy) / density).toDouble())
            arr.put((f[2] / density).toDouble())
            arr.put((f[3] / density).toDouble())
            o.put(id, arr)
        }
        return o.toString()
    }

    // ── Host-driven test harness (debug builds only) ──────────────────────────
    //
    // What an ExUnit suite running on the developer's machine drives this app with,
    // over Erlang distribution, through `Mob.Test` (test/support/device_case.ex is
    // the one consumer). No new NIF is involved: mob_nif.zig binds these methods by
    // name at load (cacheOptional), so a bridge that defines them is a bridge that
    // answers `Mob.Test.tap_xy/3`, `long_press_xy/4`, `swipe/5`, `press_down_xy/4`,
    // `type_text/2`, `delete_backward/1` and `screen_info/1`.
    //
    // Everything here is delivered IN-PROCESS: MotionEvents and KeyEvents handed to
    // this app's own views. No adb, no UiAutomation, no INJECT_EVENTS (a signature
    // permission no app can hold), no window focus and no system-gesture zones.
    //
    // The input half is a no-op outside a debuggable build: a release APK answers
    // `dispatch_failed` / `no_window` to every one of them, so none of this is an
    // input-injection surface in something shipped.
    //
    // Coordinates are dp in the ACTIVITY WINDOW's space, the space `elementFrames`
    // reports, so `frame -> centre -> tap` needs no conversion.

    private fun harnessAllowed(activity: Activity): Boolean =
        (activity.applicationInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE) != 0

    // Runs `body` on the main looper and blocks the calling (NIF) thread until it
    // finished, or for `timeoutMs`. Android runs the BEAM with exactly one scheduler
    // (-S 1:1), so the wait is bounded: an unanswered main thread must cost a
    // timeout, never a VM that stops running Erlang processes.
    //
    // Returns null on timeout. Called ON the main thread it just runs the body.
    private fun <T> onMainBlocking(timeoutMs: Long = 2000, body: () -> T): T? {
        if (Looper.myLooper() == Looper.getMainLooper()) return body()
        val latch = java.util.concurrent.CountDownLatch(1)
        val out = java.util.concurrent.atomic.AtomicReference<T?>(null)
        android.os.Handler(Looper.getMainLooper()).post {
            try {
                out.set(body())
            } catch (e: Throwable) {
                Log.w("MobBridge", "main-thread harness call failed", e)
            } finally {
                latch.countDown()
            }
        }
        val answered =
            try {
                latch.await(timeoutMs, java.util.concurrent.TimeUnit.MILLISECONDS)
            } catch (e: InterruptedException) {
                // Letting this propagate would unwind into JNI with a pending
                // exception, and the callers in mob_nif.zig do not ExceptionCheck.
                Thread.currentThread().interrupt()
                false
            }
        return if (answered) out.get() else null
    }

    /**
     * The native settle barrier: returns once everything the BEAM committed before
     * this call is on screen.
     *
     * `setRootJson` hops to the main looper, so a render the BEAM has already
     * committed may still be queued here. This posts BEHIND it (the looper is FIFO),
     * then waits for the next Choreographer frame, in which Compose recomposes and
     * lays out the tree that post installed, and then for one more post, which runs
     * after that frame's traversal finished. After it returns, the composition on
     * screen, the frame table it fills, and every tap handle it will send belong to
     * the newest render.
     *
     * `Mob.Test.settle/2` is the BEAM half of the same barrier (it proves the
     * commit); only both together stop a tap carrying the previous render's handle
     * from being rejected as stale: settle alone dropped 12 of 30 rapid taps, the
     * pair dropped none in 180.
     *
     * It also waits out a navigation's exit animation (see outgoingPages): after a
     * page change, "the newest render" includes the previous page being gone.
     *
     * Must not be called on the main thread (it would wait on itself); there it is
     * a no-op.
     */
    private fun awaitNextFrame(timeoutMs: Long = 3000) {
        if (Looper.myLooper() == Looper.getMainLooper()) return
        val deadline = SystemClock.uptimeMillis() + timeoutMs
        val main = android.os.Handler(Looper.getMainLooper())
        do {
            val latch = java.util.concurrent.CountDownLatch(1)
            main.post {
                android.view.Choreographer.getInstance().postFrameCallback {
                    // One more post: it runs after this frame's traversal (layout).
                    main.post { latch.countDown() }
                }
            }
            try {
                latch.await(deadline - SystemClock.uptimeMillis(), java.util.concurrent.TimeUnit.MILLISECONDS)
            } catch (e: InterruptedException) {
                Thread.currentThread().interrupt()
                return
            }
            // A navigation cross-fades: the outgoing page stays composed, its popup
            // windows open and its element ids answering, until the exit animation
            // ends. Keep drawing frames until it has gone, so a test that remounts a
            // page does not start on top of the previous one.
        } while (
            (outgoingPages.get() > 0 || imeAnimations.get() > 0 || keyboardPending.get()) &&
                SystemClock.uptimeMillis() < deadline
        )
        // The system can refuse to show the keyboard (another window holds the focus, a
        // "not responding" dialog among them). No animation starts then, so nothing else
        // clears this, and every later barrier would wait its whole timeout again.
        if (SystemClock.uptimeMillis() >= deadline) keyboardPending.set(false)
    }

    // How many soft-keyboard animations are running. Counted from the window's insets
    // animation callback (watchKeyboard): the page is resized on every frame of one.
    private val imeAnimations = java.util.concurrent.atomic.AtomicInteger(0)

    // A text field took focus and the soft keyboard is on its way, but its animation has
    // not started yet. Focus asks the input method to show the keyboard, and the window
    // only reports an animation once the input method has answered, so between the two
    // the page is still, and about to move.
    private val keyboardPending = java.util.concurrent.atomic.AtomicBoolean(false)

    /**
     * Reports the soft keyboard's insets animation to the native barrier, which keeps
     * drawing frames until it has ended. Call once with the activity's decor view.
     */
    fun watchKeyboard(decor: android.view.View) {
        androidx.core.view.ViewCompat.setWindowInsetsAnimationCallback(
            decor,
            object : androidx.core.view.WindowInsetsAnimationCompat.Callback(
                androidx.core.view.WindowInsetsAnimationCompat.Callback.DISPATCH_MODE_CONTINUE_ON_SUBTREE
            ) {
                override fun onPrepare(animation: androidx.core.view.WindowInsetsAnimationCompat) {
                    if (animation.isKeyboard()) {
                        keyboardPending.set(false)
                        imeAnimations.incrementAndGet()
                    }
                }

                override fun onProgress(
                    insets: androidx.core.view.WindowInsetsCompat,
                    runningAnimations: List<androidx.core.view.WindowInsetsAnimationCompat>
                ) = insets

                override fun onEnd(animation: androidx.core.view.WindowInsetsAnimationCompat) {
                    if (animation.isKeyboard()) {
                        imeAnimations.updateAndGet { maxOf(it - 1, 0) }
                    }
                }
            }
        )
    }

    private fun androidx.core.view.WindowInsetsAnimationCompat.isKeyboard(): Boolean =
        typeMask and androidx.core.view.WindowInsetsCompat.Type.ime() != 0

    /**
     * A text field took focus (`focused`) or lost it. When the soft keyboard is going to
     * rise, the barrier waits for its animation to start and end. It does not wait when
     * the keyboard is already up, or when a hardware keyboard is attached and the system
     * is set not to show the soft one with it: neither animates.
     */
    fun fieldFocusChanged(focused: Boolean) {
        val activity = activityRef?.get()
        keyboardPending.set(focused && activity != null && softKeyboardWillRise(activity))
    }

    private fun softKeyboardWillRise(activity: Activity): Boolean {
        val decor = activity.window.decorView
        val visible =
            androidx.core.view.ViewCompat.getRootWindowInsets(decor)
                ?.isVisible(androidx.core.view.WindowInsetsCompat.Type.ime()) == true
        if (visible) return false

        val configuration = activity.resources.configuration
        val hardwareKeyboard =
            configuration.keyboard != android.content.res.Configuration.KEYBOARD_NOKEYS &&
                configuration.hardKeyboardHidden == android.content.res.Configuration.HARDKEYBOARDHIDDEN_NO
        val showWithHardware =
            android.provider.Settings.Secure.getInt(
                activity.contentResolver,
                "show_ime_with_hard_keyboard",
                0
            ) != 0
        return !hardwareKeyboard || showWithHardware
    }

    // How many pages are still composed only to play their exit animation. Counted by
    // MainActivity's AnimatedContent through TrackOutgoingPage.
    private val outgoingPages = java.util.concurrent.atomic.AtomicInteger(0)

    @Composable
    fun TrackOutgoingPage(outgoing: Boolean) {
        DisposableEffect(outgoing) {
            if (outgoing) outgoingPages.incrementAndGet()
            onDispose { if (outgoing) outgoingPages.decrementAndGet() }
        }
    }

    /**
     * Called from nif_screen_info via JNI. Returns
     * [width, height, density, top, bottom, left, right] in dp.
     *
     * This is also the native settle barrier (see awaitNextFrame), reached through
     * `Mob.Test.screen_info/1` because that is the one Mob.Test call that already
     * reaches the main thread through a slot this bridge owns: nothing in Mob calls
     * it at runtime, so waiting a frame here costs nothing but a test's own pacing.
     */
    @JvmStatic
    fun screenInfo(): FloatArray {
        val activity = activityRef?.get() ?: return FloatArray(7)
        awaitNextFrame()
        val displayMetrics = activity.resources.displayMetrics
        val density = displayMetrics.density
        return onMainBlocking {
            val result = FloatArray(7)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                val metrics = activity.windowManager.currentWindowMetrics
                val insets =
                    metrics.windowInsets.getInsetsIgnoringVisibility(
                        android.view.WindowInsets.Type.systemBars() or
                            android.view.WindowInsets.Type.displayCutout()
                    )
                result[0] = metrics.bounds.width() / density
                result[1] = metrics.bounds.height() / density
                result[2] = density
                result[3] = insets.top / density
                result[4] = insets.bottom / density
                result[5] = insets.left / density
                result[6] = insets.right / density
            } else {
                val decor = activity.window.decorView
                result[0] = (decor.width.takeIf { it > 0 } ?: displayMetrics.widthPixels) / density
                result[1] = (decor.height.takeIf { it > 0 } ?: displayMetrics.heightPixels) / density
                result[2] = density
                @Suppress("DEPRECATION")
                decor.rootWindowInsets?.let { insets ->
                    result[3] = insets.systemWindowInsetTop / density
                    result[4] = insets.systemWindowInsetBottom / density
                    result[5] = insets.systemWindowInsetLeft / density
                    result[6] = insets.systemWindowInsetRight / density
                }
            }
            result
        } ?: FloatArray(7)
    }

    // One synthetic gesture at a time. These arrive as `:rpc` calls, so two Erlang
    // processes can issue them concurrently; without this a tap's DOWN lands in the
    // middle of a swipe's MOVE stream, with a different downTime, and both gestures
    // are garbage while both report success.
    private val gestureMutex = Mutex()

    // Loaded once. `load` walks the key layout files, and these run per input.
    private val virtualKeyboard: KeyCharacterMap by lazy {
        KeyCharacterMap.load(KeyCharacterMap.VIRTUAL_KEYBOARD)
    }

    // Runs `body` on the main thread and waits for it, because the caller is a BEAM
    // scheduler thread inside a NIF and needs an answer.
    //
    // Gestures must be dispatched over REAL elapsed time, not synthesised timestamps
    // inside one main-thread block, which is why `body` suspends. Android's
    // long-press detector and Compose's drag/slop handling both wait on posted
    // callbacks and frame boundaries, so a gesture that runs to completion without
    // ever yielding the main looper is seen as a single instantaneous touch: a long
    // press reads as a tap, and a drag never clears touch slop.
    private fun onMain(timeoutMs: Long = 2000, body: suspend (Activity) -> Boolean): Boolean {
        val activity = activityRef?.get() ?: return false
        if (!harnessAllowed(activity)) return false

        // `Dispatchers.Main` always posts, so blocking the main thread here would
        // wait on a coroutine that can only run on the thread we just blocked.
        if (Looper.myLooper() == Looper.getMainLooper()) {
            Log.w("MobBridge", "synthetic input called on the main thread; refusing")
            return false
        }

        val latch = java.util.concurrent.CountDownLatch(1)
        val ok = java.util.concurrent.atomic.AtomicBoolean(false)

        val job =
            mainScope.launch {
                try {
                    gestureMutex.withLock { ok.set(body(activity)) }
                } catch (e: Throwable) {
                    Log.w("MobBridge", "synthetic input failed", e)
                    ok.set(false)
                } finally {
                    latch.countDown()
                }
            }

        val finished =
            try {
                latch.await(timeoutMs, java.util.concurrent.TimeUnit.MILLISECONDS)
            } catch (e: InterruptedException) {
                Thread.currentThread().interrupt()
                false
            }

        if (!finished) {
            // Don't leave a gesture running against a view the caller has moved on
            // from; a retry would interleave with it. Cancellation unwinds through
            // `withPointer`, which sends the CANCEL.
            job.cancel()
            return false
        }
        return ok.get()
    }

    /**
     * The view a finger landing at screen (sx, sy) reaches, the way the window
     * manager routes one among this app's own windows: the topmost popup window that
     * contains the point, or that is touch-modal (focusable and not NOT_TOUCH_MODAL,
     * so it receives outside touches and dismisses on them), and the activity's
     * decor view otherwise.
     *
     * Popup windows are found through the views the frame table already tracks, so a
     * popup is reachable once any node in it carries an :id.
     */
    private fun touchTarget(decor: View, sx: Float, sy: Float): View {
        val popups =
            elementViewsById.values
                .mapNotNull { it.get()?.rootView }
                .filter { it !== decor && it.isAttachedToWindow }
                .distinct()
                .sortedBy { windowFirstSeen[it] ?: 0L }
        return popups.lastOrNull { v ->
            val loc = IntArray(2).also { v.getLocationOnScreen(it) }
            val inside = sx >= loc[0] && sx < loc[0] + v.width && sy >= loc[1] && sy < loc[1] + v.height
            val flags = (v.layoutParams as? WindowManager.LayoutParams)?.flags
            val modal =
                flags != null &&
                    (flags and
                        (WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                            WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL)) == 0
            inside || modal
        } ?: decor
    }

    private fun densityOf(activity: Activity): Float = activity.resources.displayMetrics.density

    // Guarantees the pointer stream is closed. If an exception or a cancellation
    // lands between DOWN and UP, the view tree is left believing a finger is still
    // down, and every later touch in the session is read as a second pointer.
    private suspend fun withPointer(
        target: View,
        sx: Float,
        sy: Float,
        down: Long,
        body: suspend () -> Boolean,
    ): Boolean {
        var completed = false
        try {
            val result = body()
            completed = true
            return result
        } finally {
            if (!completed) {
                motion(target, MotionEvent.ACTION_CANCEL, sx, sy, down, SystemClock.uptimeMillis())
            }
        }
    }

    // Delivers one MotionEvent to `target`; (sx, sy) are SCREEN pixels, converted to
    // the view's own space here, so a gesture that outlives a window's move still
    // lands where its finger is.
    private fun motion(target: View, action: Int, sx: Float, sy: Float, down: Long, at: Long): Boolean {
        val loc = IntArray(2).also { target.getLocationOnScreen(it) }
        val event = MotionEvent.obtain(down, at, action, sx - loc[0], sy - loc[1], 0)
        // Without this the event carries SOURCE_UNKNOWN, and the paths that branch on
        // isFromSource(SOURCE_TOUCHSCREEN) — hover, mouse-vs-touch slop — take the
        // wrong one.
        event.source = InputDevice.SOURCE_TOUCHSCREEN
        return try {
            target.dispatchTouchEvent(event)
        } finally {
            event.recycle()
        }
    }

    // A point in the activity window (dp) as a screen pixel, plus the view that
    // receives a finger there.
    private class Touch(val target: View, val sx: Float, val sy: Float)

    private fun touchAt(activity: Activity, x: Float, y: Float): Touch? {
        val decor = activity.window?.decorView ?: return null
        val origin = IntArray(2).also { decor.getLocationOnScreen(it) }
        val density = activity.resources.displayMetrics.density
        val sx = origin[0] + x * density
        val sy = origin[1] + y * density
        return Touch(touchTarget(decor, sx, sy), sx, sy)
    }

    // Every one of these returns whether the events were actually CONSUMED, not
    // whether they were sent. `dispatchTouchEvent` and `dispatchKeyEvent` already
    // tell us; discarding that and returning a bare `true` would make
    // mob_nif.zig's :dispatch_failed and :no_first_responder unreachable.

    /**
     * A tap at (x, y) dp: DOWN then UP, to whichever of this app's windows a finger
     * would reach there (see touchTarget).
     */
    @JvmStatic
    fun tapXy(x: Float, y: Float): Boolean =
        onMain { activity ->
            val t = touchAt(activity, x, y)
            if (t == null || heldPress != null) {
                false
            } else {
                val down = SystemClock.uptimeMillis()
                withPointer(t.target, t.sx, t.sy, down) {
                    val pressed = motion(t.target, MotionEvent.ACTION_DOWN, t.sx, t.sy, down, down)
                    val released =
                        motion(t.target, MotionEvent.ACTION_UP, t.sx, t.sy, down, SystemClock.uptimeMillis())
                    pressed || released
                }
            }
        }

    @JvmStatic
    fun longPressXy(x: Float, y: Float, durationMs: Long): Boolean =
        onMain(durationMs + 3000) { activity ->
            val t = touchAt(activity, x, y)
            if (t == null || heldPress != null) {
                false
            } else {
                val down = SystemClock.uptimeMillis()
                withPointer(t.target, t.sx, t.sy, down) {
                    var handled = motion(t.target, MotionEvent.ACTION_DOWN, t.sx, t.sy, down, down)
                    // Hold for real time, reporting the stationary finger, so the
                    // long-press timeout actually elapses on the looper.
                    var now = down
                    while (now - down < durationMs) {
                        delay(50)
                        now = SystemClock.uptimeMillis()
                        handled = motion(t.target, MotionEvent.ACTION_MOVE, t.sx, t.sy, down, now) || handled
                    }
                    motion(t.target, MotionEvent.ACTION_UP, t.sx, t.sy, down, SystemClock.uptimeMillis()) ||
                        handled
                }
            }
        }

    @JvmStatic
    fun swipeXy(x1: Float, y1: Float, x2: Float, y2: Float): Boolean =
        onMain(5000) { activity ->
            val t = touchAt(activity, x1, y1)
            if (t == null || heldPress != null) {
                false
            } else {
                val density = densityOf(activity)
                val ex = t.sx + (x2 - x1) * density
                val ey = t.sy + (y2 - y1) * density
                val down = SystemClock.uptimeMillis()
                val steps = 16
                withPointer(t.target, t.sx, t.sy, down) {
                    var handled = motion(t.target, MotionEvent.ACTION_DOWN, t.sx, t.sy, down, down)
                    // Enough intermediate points, spread over real frames, to clear
                    // touch slop and give a fling a velocity to work with. A DOWN/UP
                    // pair with nothing between reads as a tap.
                    for (step in 1..steps) {
                        delay(16)
                        val f = step.toFloat() / steps
                        handled =
                            motion(
                                t.target,
                                MotionEvent.ACTION_MOVE,
                                t.sx + (ex - t.sx) * f,
                                t.sy + (ey - t.sy) * f,
                                down,
                                SystemClock.uptimeMillis(),
                            ) || handled
                    }
                    motion(t.target, MotionEvent.ACTION_UP, ex, ey, down, SystemClock.uptimeMillis()) || handled
                }
            }
        }

    // ── Held press ───────────────────────────────────────────────────────────
    //
    // A press that stays down across NIF calls, so a test can hold a finger on a
    // node, look at the app, and only then lift it: press_down_xy, press_move_xy and
    // press_up_xy in Mob.Test. State lives here, touched only on the main thread.
    // The other synthetic gestures refuse while a press is held: their DOWN would
    // restart the view tree's gesture stream under the held finger.
    private class HeldPress(
        val target: View,
        val down: Long,
        var sx: Float,
        var sy: Float,
        val token: Long,
    )

    private var heldPress: HeldPress? = null
    private var heldPressToken = 0L

    // Result codes, decoded by mob_nif.zig (pressResult). Keep in sync.
    private const val PRESS_OK = 0
    private const val PRESS_DISPATCH_FAILED = 1
    private const val PRESS_ALREADY_DOWN = 2
    private const val PRESS_NO_WINDOW = 3
    private const val PRESS_NOT_DOWN = 4
    private const val PRESS_WINDOW_GONE = 5
    private const val PRESS_TIMEOUT = 6

    // onMain for calls that need to say more than yes/no. A false from onMain with
    // an activity present means the UI thread didn't answer in time (another gesture
    // holding the mutex, a busy looper) or the body threw: not "no window".
    private fun onMainCode(timeoutMs: Long = 2000, body: suspend (Activity) -> Int): Int {
        val activity = activityRef?.get()
        if (activity == null || !harnessAllowed(activity)) return PRESS_NO_WINDOW
        var code = PRESS_TIMEOUT
        val ran =
            onMain(timeoutMs) { a ->
                code = body(a)
                true
            }
        return if (ran) code else PRESS_TIMEOUT
    }

    /**
     * Puts a finger down at (x, y) dp and leaves it there: a genuine held pointer.
     * `maxHoldMs` bounds the hold; on expiry the press is CANCELLED (not released),
     * so a test that dies between down and up cannot leave the app believing a finger
     * is on the glass.
     */
    @JvmStatic
    fun pressDownXy(x: Float, y: Float, maxHoldMs: Long): Int =
        onMainCode { activity ->
            val t = touchAt(activity, x, y)
            when {
                heldPress != null -> PRESS_ALREADY_DOWN
                t == null -> PRESS_NO_WINDOW
                else -> {
                    val down = SystemClock.uptimeMillis()
                    if (!motion(t.target, MotionEvent.ACTION_DOWN, t.sx, t.sy, down, down)) {
                        // Nothing took the DOWN, so nothing is tracking this pointer;
                        // close the stream rather than hold a finger no view will see lift.
                        motion(t.target, MotionEvent.ACTION_CANCEL, t.sx, t.sy, down, SystemClock.uptimeMillis())
                        PRESS_DISPATCH_FAILED
                    } else {
                        val token = ++heldPressToken
                        heldPress = HeldPress(t.target, down, t.sx, t.sy, token)
                        mainScope.launch {
                            delay(maxHoldMs)
                            val held = heldPress
                            if (held != null && held.token == token) {
                                Log.w("MobBridge", "held press exceeded ${maxHoldMs}ms; cancelling it")
                                heldPress = null
                                motion(held.target, MotionEvent.ACTION_CANCEL, held.sx, held.sy, held.down,
                                    SystemClock.uptimeMillis())
                            }
                        }
                        PRESS_OK
                    }
                }
            }
        }

    /** Moves the held finger to (x, y) dp, in steps over real frames so slop can be crossed. */
    @JvmStatic
    fun pressMoveXy(x: Float, y: Float): Int =
        onMainCode(5000) { activity ->
            val held = heldPress
            val decor = activity.window?.decorView
            when {
                held == null -> PRESS_NOT_DOWN
                decor == null || !held.target.isAttachedToWindow -> {
                    heldPress = null
                    PRESS_WINDOW_GONE
                }
                else -> {
                    val origin = IntArray(2).also { decor.getLocationOnScreen(it) }
                    val density = densityOf(activity)
                    val ex = origin[0] + x * density
                    val ey = origin[1] + y * density
                    val sx = held.sx
                    val sy = held.sy
                    val steps = 8
                    for (step in 1..steps) {
                        delay(16)
                        // The max-hold timer runs on this dispatcher too, and may
                        // have cancelled the press between steps.
                        if (heldPress !== held) return@onMainCode PRESS_NOT_DOWN
                        val f = step.toFloat() / steps
                        held.sx = sx + (ex - sx) * f
                        held.sy = sy + (ey - sy) * f
                        motion(held.target, MotionEvent.ACTION_MOVE, held.sx, held.sy, held.down,
                            SystemClock.uptimeMillis())
                    }
                    PRESS_OK
                }
            }
        }

    /** Lifts the held finger at (x, y) dp, moving it there first if it is elsewhere. */
    @JvmStatic
    fun pressUpXy(x: Float, y: Float): Int =
        onMainCode { activity ->
            val held = heldPress
            val decor = activity.window?.decorView
            when {
                held == null -> PRESS_NOT_DOWN
                decor == null || !held.target.isAttachedToWindow -> {
                    heldPress = null
                    PRESS_WINDOW_GONE
                }
                else -> {
                    heldPress = null
                    val origin = IntArray(2).also { decor.getLocationOnScreen(it) }
                    val density = densityOf(activity)
                    val ux = origin[0] + x * density
                    val uy = origin[1] + y * density
                    if (ux != held.sx || uy != held.sy) {
                        motion(held.target, MotionEvent.ACTION_MOVE, ux, uy, held.down, SystemClock.uptimeMillis())
                    }
                    motion(held.target, MotionEvent.ACTION_UP, ux, uy, held.down, SystemClock.uptimeMillis())
                    PRESS_OK
                }
            }
        }

    @JvmStatic
    fun typeText(text: String): Boolean =
        onMain { activity ->
            // Key events rather than an InputConnection: Compose's text fields own
            // their own connection, and this is the path a real keyboard takes.
            if (activity.currentFocus == null) {
                // Nothing focused. Dispatching anyway and returning true is what would
                // make :no_first_responder unreachable.
                false
            } else {
                val events = virtualKeyboard.getEvents(text.toCharArray())
                if (events == null) {
                    // getEvents returns null if ANY character has no key sequence on
                    // the virtual keyboard (non-ASCII, emoji, accented Latin). The
                    // whole string is rejected, so the call failed.
                    Log.w("MobBridge", "typeText: no key sequence available (ASCII only)")
                    false
                } else {
                    var handled = false
                    for (event in events) {
                        handled = activity.dispatchKeyEvent(event) || handled
                    }
                    handled
                }
            }
        }

    @JvmStatic
    fun deleteBackward(): Boolean =
        onMain { activity ->
            if (activity.currentFocus == null) false else sendKey(activity, KeyEvent.KEYCODE_DEL)
        }

    // `clearText` is deliberately NOT implemented: backspacing in a loop is
    // dispatched far faster than the field recomposes, so the events coalesce (about
    // four of two hundred registered), and Ctrl+A does not select in a Compose text
    // field. A method that returns true having cleared nothing is worse than an absent
    // one: `Mob.Test.capabilities/1` reports `clear_text: false` and a call returns
    // `{:error, :not_loaded}`.

    private fun sendKey(activity: Activity, code: Int, meta: Int = 0): Boolean {
        val t = SystemClock.uptimeMillis()
        val pressed = activity.dispatchKeyEvent(KeyEvent(t, t, KeyEvent.ACTION_DOWN, code, 0, meta))
        val released =
            activity.dispatchKeyEvent(KeyEvent(t, SystemClock.uptimeMillis(), KeyEvent.ACTION_UP, code, 0, meta))
        return pressed || released
    }

    /**
     * Capture the activity window in-process and return PNG/JPEG bytes.
     * Called from nif_screenshot/3 via JNI. `scale` is a multiplier of native
     * resolution (1.0 = full, 0.5 = half). Returns null when there is no live
     * window (e.g. backgrounded) so the NIF can report {:error, :no_window}.
     */
    @JvmStatic
    fun screenshot(format: String, quality: Int, scale: Double): ByteArray? {
        val activity = activityRef?.get() ?: return null
        val window = activity.window ?: return null
        val decor = window.decorView
        val w = decor.width
        val h = decor.height
        if (w <= 0 || h <= 0) return null

        val src = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888)
        val latch = java.util.concurrent.CountDownLatch(1)
        var ok = false
        val handler = android.os.Handler(android.os.Looper.getMainLooper())

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            PixelCopy.request(window, src, { result ->
                ok = result == PixelCopy.SUCCESS
                latch.countDown()
            }, handler)
        } else {
            // Pre-O fallback: draw the decor view (misses SurfaceView/GL layers).
            handler.post {
                ok =
                    try {
                        decor.draw(android.graphics.Canvas(src)); true
                    } catch (e: Throwable) {
                        false
                    }
                latch.countDown()
            }
        }

        if (!latch.await(2, java.util.concurrent.TimeUnit.SECONDS) || !ok) return null

        val bmp =
            if (scale > 0.0 && scale != 1.0) {
                Bitmap.createScaledBitmap(
                    src,
                    (w * scale).toInt().coerceAtLeast(1),
                    (h * scale).toInt().coerceAtLeast(1),
                    true
                )
            } else {
                src
            }

        val out = java.io.ByteArrayOutputStream()
        if (format == "jpeg") {
            bmp.compress(Bitmap.CompressFormat.JPEG, quality.coerceIn(0, 100), out)
        } else {
            bmp.compress(Bitmap.CompressFormat.PNG, 100, out)
        }
        return out.toByteArray()
    }

    /**
     * Read a scroll view's offset/extent as a flat JSON object (the shape
     * Mob.Test.scroll_info/2 decodes). Returns null when no scroll view is
     * registered under `id`. `kind` is "pixel" for ScrollState (px units) or
     * "index" for LazyListState (item-index units; viewport = visible items).
     *
     * Compose snapshot state may only be read on the main thread: this arrives on
     * a NIF thread, and reading `ScrollState.value` or `LazyListState.layoutInfo`
     * there threw IllegalStateException ("Reading a state that was created after
     * the snapshot was taken") and took the app down. The read is marshalled onto
     * the main looper and the NIF thread waits for it.
     */
    @JvmStatic
    fun scrollInfo(id: String): String? = onMainBlocking { scrollInfoOnMain(id) }

    private fun scrollInfoOnMain(id: String): String? {
        val h = scrollHandlesById[id] ?: return null

        h.scrollState?.let { s ->
            val vw = h.viewportW.toDouble()
            val vh = h.viewportH.toDouble()
            val maxV = s.maxValue.toDouble()
            val off = s.value.toDouble()
            val o = JSONObject()
            if (h.horizontal) {
                o.put("offset_x", off); o.put("offset_y", 0.0)
                o.put("content_w", maxV + vw); o.put("content_h", vh)
                o.put("max_x", maxV); o.put("max_y", 0.0)
            } else {
                o.put("offset_x", 0.0); o.put("offset_y", off)
                o.put("content_w", vw); o.put("content_h", maxV + vh)
                o.put("max_x", 0.0); o.put("max_y", maxV)
            }
            // The viewport is its own width and its own height; the two used to
            // be the same number, so a wide-and-short scroll read as a square.
            o.put("viewport_w", vw); o.put("viewport_h", vh)
            o.put("kind", "pixel")
            return o.toString()
        }

        h.lazyState?.let { ls ->
            val li = ls.layoutInfo
            val total = li.totalItemsCount.toDouble()
            val visible = li.visibleItemsInfo.size.toDouble()
            val first = ls.firstVisibleItemIndex.toDouble()
            val maxIdx = (total - visible).coerceAtLeast(0.0)
            val o = JSONObject()
            o.put("offset_x", 0.0); o.put("offset_y", first)
            o.put("content_w", 0.0); o.put("content_h", total)
            o.put("viewport_w", 0.0); o.put("viewport_h", visible)
            o.put("max_x", 0.0); o.put("max_y", maxIdx)
            o.put("kind", "index")
            return o.toString()
        }

        return null
    }

    /**
     * Scroll the view registered under `id` to absolute (x, y). Pixel views use
     * the relevant axis; index lists use y as an item index. Runs the suspend
     * scroll on the main thread and blocks the NIF thread until it completes.
     */
    @JvmStatic
    fun scrollTo(id: String, x: Double, y: Double): Boolean {
        val h = scrollHandlesById[id] ?: return false
        val latch = java.util.concurrent.CountDownLatch(1)
        var ok = false
        mainScope.launch {
            try {
                val s = h.scrollState
                val ls = h.lazyState
                when {
                    s != null -> {
                        val target = (if (h.horizontal) x else y).toInt()
                        s.scrollTo(target.coerceIn(0, s.maxValue))
                        ok = true
                    }
                    ls != null -> {
                        ls.scrollToItem(y.toInt().coerceAtLeast(0))
                        ok = true
                    }
                }
            } catch (e: Throwable) {
                ok = false
            } finally {
                latch.countDown()
            }
        }
        latch.await(2, java.util.concurrent.TimeUnit.SECONDS)
        return ok
    }

    private var activityRef: WeakReference<Activity>? = null

    /** Called from mob_nif.c via JNI — initialise anything activity-scoped. */
    @JvmStatic
    fun init(activity: Activity) {
        activityRef = WeakReference(activity)
        extractOtpIfNeeded(activity)
        copyMobLogos(activity)
        ensureUsbReceiver(activity.applicationContext)
    }

    /**
     * Lock the activity to an ActivityInfo.SCREEN_ORIENTATION_* constant
     * (SCREEN_ORIENTATION_UNSPECIFIED = -1 to unlock). Called from
     * mob_nif.zig's nif_device_lock_orientation via the cached orientationLock
     * JMethodID. setRequestedOrientation must run on the UI thread.
     */
    @JvmStatic
    fun orientationLock(orientation: Int) {
        val activity = activityRef?.get() ?: return
        activity.runOnUiThread {
            try {
                activity.requestedOrientation = orientation
            } catch (_: Throwable) {
            }
        }
    }

    /**
     * Keep the screen on (FLAG_KEEP_SCREEN_ON) while `on != 0`, clear it
     * otherwise. Called from mob_nif.zig's nif_device_keep_awake via the cached
     * keepAwake JMethodID. Window flags must be set on the UI thread. No
     * permission required.
     */
    @JvmStatic
    fun keepAwake(on: Int) {
        val activity = activityRef?.get() ?: return
        activity.runOnUiThread {
            if (on != 0) {
                activity.window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
            } else {
                activity.window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
            }
        }
    }

    /**
     * Extracts the bundled OTP runtime from `assets/otp.zip` into `<filesDir>/otp/`.
     *
     * Release builds (assembleRelease / bundleRelease) ship the OTP tree as an
     * asset zip because Play Store installs can't `adb push` it. The extractor
     * runs once on first launch (and again after each app update, keyed by
     * PackageInfo.lastUpdateTime).
     *
     * Debug builds skip extraction — `mix mob.deploy --native --android` pushes
     * the OTP tree directly to `<filesDir>/otp/` via adb, so no asset zip exists
     * and this method becomes a no-op.
     *
     * Pattern mirrors elixir-desktop's `Bridge.kt:unpackZip()`.
     */
    private fun extractOtpIfNeeded(activity: Activity) {
        val assetList = try { activity.assets.list("") ?: emptyArray() } catch (_: Exception) { return }
        if ("otp.zip" !in assetList) return

        val otpDir = java.io.File(activity.filesDir, "otp")
        val marker = java.io.File(otpDir, ".installed_version")
        val expectedVersion = activity.packageManager
            .getPackageInfo(activity.packageName, 0).lastUpdateTime.toString()

        if (marker.exists() && marker.readText() == expectedVersion) return

        if (otpDir.exists()) otpDir.deleteRecursively()
        otpDir.mkdirs()

        activity.assets.open("otp.zip").use { input ->
            java.util.zip.ZipInputStream(java.io.BufferedInputStream(input)).use { zis ->
                val buffer = ByteArray(8192)
                while (true) {
                    val entry = zis.nextEntry ?: break
                    val out = java.io.File(otpDir, entry.name)
                    if (entry.isDirectory) {
                        out.mkdirs()
                    } else {
                        out.parentFile?.mkdirs()
                        java.io.FileOutputStream(out).use { fos ->
                            var n = zis.read(buffer)
                            while (n != -1) { fos.write(buffer, 0, n); n = zis.read(buffer) }
                        }
                    }
                    zis.closeEntry()
                }
            }
        }

        marker.writeText(expectedVersion)
        android.util.Log.i("MobBridge", "extracted OTP runtime, version=$expectedVersion")
    }

    /** Extracts Mob logo PNGs from APK assets to the OTP root so Elixir can reference them. */
    private fun copyMobLogos(activity: Activity) {
        val otpDir = java.io.File(activity.filesDir, "otp").also { it.mkdirs() }
        listOf("mob_logo_dark.png", "mob_logo_light.png").forEach { name ->
            try {
                activity.assets.open(name).use { input ->
                    java.io.File(otpDir, name).outputStream().use { output -> input.copyTo(output) }
                }
            } catch (e: Exception) {
                android.util.Log.w("MobBridge", "Could not copy logo asset $name: $e")
            }
        }
    }

    /**
     * Called from nif_color_scheme via JNI. Returns "light" or "dark" based on
     * the current night-mode UI configuration. Falls back to "light" if the
     * activity is gone (shouldn't happen in practice).
     */
    @JvmStatic
    fun getColorScheme(): String {
        val activity = activityRef?.get() ?: return "light"
        val nightMode =
            activity.resources.configuration.uiMode and
                android.content.res.Configuration.UI_MODE_NIGHT_MASK
        return if (nightMode == android.content.res.Configuration.UI_MODE_NIGHT_YES) "dark"
        else "light"
    }

    /** Called from nif_exit_app via JNI — backgrounds the app without killing it. */
    @JvmStatic
    fun moveToBack() {
        activityRef?.get()?.let { activity ->
            activity.runOnUiThread { activity.moveTaskToBack(true) }
        }
    }

    /**
     * Called from MainActivity.onConfigurationChanged when uiMode flips.
     * Forwards to the BEAM via JNI so Mob.Device :appearance subscribers
     * see {:mob_device, :color_scheme_changed, :light | :dark}.
     */
    @JvmStatic
    fun notifyColorSchemeChanged(scheme: String) {
        nativeNotifyColorScheme(scheme)
    }

    /** JNI bridge — implemented in beam_jni.c. */
    @JvmStatic external fun nativeNotifyColorScheme(scheme: String)

    /** Called from mob_nif.c's nif_set_root — updates Compose state. */
    @JvmStatic
    fun setRootJson(json: String, transition: String) {
        // nif_set_root reaches this from a BEAM scheduler thread — get_jenv has to
        // AttachCurrentThread precisely because that thread is not the main one. Writing
        // _rootState there races the main thread: if a render lands while Compose is
        // disposing the composition (activity destroy), the SlotWriter's gap accounting
        // is corrupted and close() throws ArrayIndexOutOfBoundsException with a negative
        // srcPos. setTheme above already hops to the main looper for exactly this reason;
        // the root tree — written on EVERY render — did not.
        //
        // Parsing is pure, so it stays off the main thread. Everything that the
        // composition reads is touched inside the post, which also keeps the navKey and
        // epoch reads atomic with the write that uses them.
        val node = JSONObject(json).toMobNode()

        android.os.Handler(android.os.Looper.getMainLooper()).post {
            // Navigation transitions mean a genuinely different screen — old list state
            // is no longer relevant and would scroll the wrong list to a stale position.
            val newKey = if (transition != "none") {
                lazyListStates.clear()
                scrollHandlesById.clear()
                elementFramesById.clear()
                elementViewsById.clear()
                elementOwnersById.clear()
                _rootState.value.navKey + 1
            } else {
                _rootState.value.navKey
            }
            _rootState.value = RootState(newKey, transition, node, _rootState.value.epoch + 1)
        }
    }

    /** Called from Compose onClick — routes tap back to BEAM via C. */
    @JvmStatic
    external fun nativeSendTap(handle: Int)

    /** Called from Compose onChange — routes change value back to BEAM via C. */
    @JvmStatic
    external fun nativeSendChangeStr(handle: Int, value: String)
    @JvmStatic
    external fun nativeSendChangeBool(handle: Int, value: Boolean)
    @JvmStatic
    external fun nativeSendChangeFloat(handle: Int, value: Float)

    @JvmStatic external fun nativeSendFocus(handle: Int)
    @JvmStatic external fun nativeSendBlur(handle: Int)
    @JvmStatic external fun nativeSendSubmit(handle: Int)

    /** Routes a positioned drag on a canvas back to the BEAM. Mirrors what iOS
     *  MobCanvasView already does; both land on mob_send_drag, so both produce
     *  {:drag, tag, %{x:, y:, dx:, dy:, phase:}}. */
    @JvmStatic
    external fun nativeSendDrag(handle: Int, x: Float, y: Float, dx: Float, dy: Float, phase: String)

    /** Called from BackHandler in MainActivity when the system back gesture fires. */
    @JvmStatic external fun nativeHandleBack()

    // ── Native delivery stubs — implemented in beam_jni.c ────────────────────
    @JvmStatic external fun nativeDeliverAtom2(pid: Long, a1: String, a2: String)
    @JvmStatic external fun nativeDeliverAtom3(pid: Long, a1: String, a2: String, a3: String)
    @JvmStatic external fun nativeDeliverMotion(pid: Long, ax: Double, ay: Double, az: Double,
                                                  gx: Double, gy: Double, gz: Double, ts: Long)
    @JvmStatic external fun nativeDeliverMotionMag(pid: Long, ax: Double, ay: Double, az: Double,
                                                  gx: Double, gy: Double, gz: Double,
                                                  mx: Double, my: Double, mz: Double,
                                                  heading: Double, ts: Long)
    @JvmStatic external fun nativeDeliverFileResult(pid: Long, event: String, sub: String, json: String?)
    @JvmStatic external fun nativeDeliverPushToken(pid: Long, token: String)
    @JvmStatic external fun nativeDeliverNotification(pid: Long, json: String)
    @JvmStatic external fun nativeSetLaunchNotification(json: String?)
    @JvmStatic external fun nativeDeliverWebViewMessage(pid: Long, json: String)
    @JvmStatic external fun nativeDeliverWebViewBlocked(pid: Long, url: String)
    @JvmStatic external fun nativeDeliverAlertAction(action: String)

    // ── Pending callback PIDs ──────────────────────────────────────────────
    var pendingPermissionPid:  Long = 0
    var pendingPermissionCap:  String = ""
    var pendingFilesPid:       Long = 0

    // ── Permissions ────────────────────────────────────────────────────────
    @JvmStatic
    fun request_permission(pid: Long, cap: String) {
        pendingPermissionPid = pid
        pendingPermissionCap = cap
        val activity = activityRef?.get() ?: run {
            nativeDeliverAtom3(pid, "permission", cap, "denied"); return
        }
        val perms = when (cap) {
            "camera"        -> arrayOf(android.Manifest.permission.CAMERA)
            "microphone"    -> arrayOf(android.Manifest.permission.RECORD_AUDIO)
            "photo_library" -> if (android.os.Build.VERSION.SDK_INT >= 33)
                arrayOf(android.Manifest.permission.READ_MEDIA_IMAGES, android.Manifest.permission.READ_MEDIA_VIDEO)
            else arrayOf(android.Manifest.permission.READ_EXTERNAL_STORAGE)
            "notifications" -> if (android.os.Build.VERSION.SDK_INT >= 33)
                arrayOf(android.Manifest.permission.POST_NOTIFICATIONS)
            else { nativeDeliverAtom3(pid, "permission", "notifications", "granted"); return }
            // Fall through to a plugin-supplied capability (e.g. mob_location
            // once :location leaves core). Unknown -> denied.
            else -> io.mob.plugin.MobPluginBootstrap.permissionsFor(cap)
                ?: run { nativeDeliverAtom3(pid, "permission", cap, "denied"); return }
        }
        if (perms.all { ContextCompat.checkSelfPermission(activity, it) == PackageManager.PERMISSION_GRANTED }) {
            nativeDeliverAtom3(pid, "permission", cap, "granted")
        } else {
            ActivityCompat.requestPermissions(activity, perms, PERM_REQUEST_CODE)
        }
    }

    @JvmStatic
    fun onPermissionResult(granted: Boolean) {
        nativeDeliverAtom3(pendingPermissionPid, "permission", pendingPermissionCap, if (granted) "granted" else "denied")
    }

    // ── File picker ───────────────────────────────────────────────────────
    @JvmStatic
    fun files_pick(pid: Long, typesJson: String) {
        pendingFilesPid = pid
        activityRef?.get()?.let { (it as? MainActivity)?.launchFilePicker() }
            ?: nativeDeliverAtom2(pid, "files", "cancelled")
    }

    @JvmStatic
    fun handleFilesResult(uris: List<Uri>) {
        val pid = pendingFilesPid
        if (uris.isEmpty()) { nativeDeliverAtom2(pid, "files", "cancelled"); return }
        val activity = activityRef?.get() ?: return
        Thread {
            try {
                val items = uris.mapIndexed { i, uri ->
                    val name = uri.lastPathSegment ?: "file_$i"
                    val tmp = File(activity.cacheDir, "mob_file_${System.currentTimeMillis()}_$name")
                    activity.contentResolver.openInputStream(uri)?.use { it.copyTo(tmp.outputStream()) }
                    val size = tmp.length()
                    val mime = activity.contentResolver.getType(uri) ?: "application/octet-stream"
                    """{"path":"${tmp.absolutePath}","name":"$name","mime":"$mime","size":$size}"""
                }
                val json = "[${items.joinToString(",")}]"
                nativeDeliverFileResult(pid, "files", "picked", json)
            } catch (e: Exception) {
                nativeDeliverAtom2(pid, "files", "cancelled")
            }
        }.start()
    }

    // ── Audio recording ───────────────────────────────────────────────────
    private var audioRecorder: MediaRecorder? = null
    private var audioPath: String? = null
    private var audioStartMs: Long = 0
    private var audioPid: Long = 0

    @JvmStatic
    fun audio_start_recording(pid: Long, optsJson: String) {
        audioPid = pid
        val activity = activityRef?.get() ?: return
        activity.runOnUiThread {
            try {
                val tmp = File(activity.cacheDir, "mob_audio_${System.currentTimeMillis()}.m4a")
                audioPath = tmp.absolutePath
                audioStartMs = SystemClock.elapsedRealtime()
                val rec = if (android.os.Build.VERSION.SDK_INT >= 31)
                    MediaRecorder(activity)
                else @Suppress("DEPRECATION") MediaRecorder()
                rec.setAudioSource(MediaRecorder.AudioSource.MIC)
                rec.setOutputFormat(MediaRecorder.OutputFormat.MPEG_4)
                rec.setAudioEncoder(MediaRecorder.AudioEncoder.AAC)
                rec.setOutputFile(audioPath)
                rec.prepare()
                rec.start()
                audioRecorder = rec
            } catch (e: Exception) {
                nativeDeliverAtom3(pid, "audio", "error", "setup_failed")
            }
        }
    }

    @JvmStatic
    fun audio_stop_recording() {
        val rec = audioRecorder ?: return
        val pid = audioPid
        val path = audioPath ?: return
        val duration = (SystemClock.elapsedRealtime() - audioStartMs) / 1000.0
        audioRecorder = null
        try {
            rec.stop()
            rec.release()
            val json = """[{"path":"$path","duration":$duration}]"""
            nativeDeliverFileResult(pid, "audio", "recorded", json)
        } catch (e: Exception) {
            nativeDeliverAtom3(pid, "audio", "error", "stop_failed")
        }
    }

    // ── Audio input metering (mic level probe, no recording kept) ──────────
    // Pairs with Mob.Audio.start_input_metering/input_level/stop_input_metering
    // and the zig NIF (mob). MediaRecorder to a throwaway file with getMaxAmplitude
    // as the level; the NIF converts amplitude (0..32767, -1 = not metering) to dBFS.
    private var meterRecorder: MediaRecorder? = null
    private var meterPath: String? = null

    @JvmStatic
    fun audio_start_input_metering() {
        val activity = activityRef?.get() ?: return
        activity.runOnUiThread {
            try {
                val tmp = File(activity.cacheDir, "mob_meter_${System.currentTimeMillis()}.m4a")
                meterPath = tmp.absolutePath
                val rec = if (android.os.Build.VERSION.SDK_INT >= 31)
                    MediaRecorder(activity)
                else @Suppress("DEPRECATION") MediaRecorder()
                rec.setAudioSource(MediaRecorder.AudioSource.MIC)
                rec.setOutputFormat(MediaRecorder.OutputFormat.MPEG_4)
                rec.setAudioEncoder(MediaRecorder.AudioEncoder.AAC)
                rec.setOutputFile(meterPath)
                rec.prepare()
                rec.start()
                meterRecorder = rec
            } catch (e: Exception) {
                meterRecorder = null
            }
        }
    }

    @JvmStatic
    fun audio_input_level(): Int {
        val rec = meterRecorder ?: return -1
        return try { rec.maxAmplitude } catch (e: Exception) { -1 }
    }

    @JvmStatic
    fun audio_stop_input_metering() {
        val rec = meterRecorder ?: return
        meterRecorder = null
        try {
            rec.stop()
            rec.release()
        } catch (e: Exception) {
        }
        meterPath?.let { runCatching { File(it).delete() } }
        meterPath = null
    }

    // ── Audio playback ─────────────────────────────────────────────────────
    private var audioPlayer: MediaPlayer? = null
    private var playbackPid: Long = 0
    private var playbackPath: String? = null

    @JvmStatic
    fun audio_play(pid: Long, path: String, optsJson: String) {
        playbackPid  = pid
        playbackPath = path
        val activity = activityRef?.get() ?: return
        activity.runOnUiThread {
            try {
                audioPlayer?.release()
                audioPlayer = null
                val opts = org.json.JSONObject(optsJson)
                val loop   = opts.optBoolean("loop", false)
                val volume = opts.optDouble("volume", 1.0).toFloat()
                val player = MediaPlayer()
                player.setDataSource(path)
                player.isLooping = loop
                player.setVolume(volume, volume)
                player.setOnCompletionListener {
                    val p = playbackPid
                    val pp = playbackPath ?: ""
                    audioPlayer = null
                    playbackPath = null
                    val json = """[{"path":"$pp"}]"""
                    nativeDeliverFileResult(p, "audio", "playback_finished", json)
                }
                player.setOnErrorListener { _, _, _ ->
                    val p = playbackPid
                    audioPlayer = null
                    playbackPath = null
                    nativeDeliverAtom3(p, "audio", "playback_error", "player_error")
                    true
                }
                player.prepare()
                player.start()
                audioPlayer = player
            } catch (e: Exception) {
                nativeDeliverAtom3(pid, "audio", "playback_error", "setup_failed")
            }
        }
    }

    // ── Scheduled audio playback (sample-accurate sync) ───────────────────
    //
    // Schedules `path` to start at absolute local wall-clock time `atWallMs`
    // (in `System.currentTimeMillis()` terms). Each scheduled note runs on
    // a dedicated audio-priority thread that sleeps until just before the
    // target moment, busy-waits the final ~3 ms for precise wakeup, then
    // writes the entire WAV to a freshly-built AudioTrack in STATIC mode
    // and calls play(). The audio hardware clock then fires the samples
    // at its sample rate.
    //
    // Per-device calibration: `AudioManager.PROPERTY_OUTPUT_FRAMES_PER_BUFFER`
    // gives the device's native low-latency buffer hint; we subtract that
    // converted-to-ms from the target as our best estimate of end-to-end
    // output latency. Pro-audio capable devices report tiny values
    // (~2 ms); budget devices report larger (~20–40 ms).
    private val scheduledTracks = mutableListOf<AudioTrack>()
    private var cachedOutputLatencyMs: Long = -1L

    // WAV-header cache. Re-parsing the chunk walker each call costs
    // ~5–10 ms. Cache the format/offset record (small) — NOT the PCM
    // bytes, which can be tens of MB per stem. Streaming reads happen
    // from disk via RandomAccessFile inside the audio thread.
    private val wavCache = java.util.concurrent.ConcurrentHashMap<String, WavInfo>()

    // Pre-warm flag: at the first audio_play_at we play a brief silent
    // buffer so the audio HAL is hot before the first real note hits.
    // Without this the first note inherits cold-start latency.
    private var audioWarmedUp = false

    private fun warmUpAudio() {
        if (audioWarmedUp) return
        audioWarmedUp = true
        try {
            val minBuf = AudioTrack.getMinBufferSize(
                44100, AudioFormat.CHANNEL_OUT_MONO, AudioFormat.ENCODING_PCM_16BIT,
            )
            val warm = AudioTrack.Builder()
                .setAudioAttributes(
                    AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_MEDIA)
                        .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                        .build(),
                )
                .setAudioFormat(
                    AudioFormat.Builder()
                        .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                        .setSampleRate(44100)
                        .setChannelMask(AudioFormat.CHANNEL_OUT_MONO)
                        .build(),
                )
                .setBufferSizeInBytes(minBuf)
                .setTransferMode(AudioTrack.MODE_STATIC)
                .build()
            val silence = ByteArray(minBuf)
            warm.write(silence, 0, silence.size)
            warm.setVolume(0f)
            warm.play()
            android.os.Handler(activityRef?.get()?.mainLooper ?: return).postDelayed({
                try { warm.stop(); warm.release() } catch (_: Exception) {}
            }, 200)
        } catch (_: Exception) {}
    }

    private fun outputLatencyMs(): Long {
        if (cachedOutputLatencyMs >= 0) return cachedOutputLatencyMs
        val activity = activityRef?.get() ?: return 0L
        val am = activity.getSystemService(Activity.AUDIO_SERVICE) as? AudioManager
        val frames = am?.getProperty(AudioManager.PROPERTY_OUTPUT_FRAMES_PER_BUFFER)?.toIntOrNull() ?: 1024
        val rate = am?.getProperty(AudioManager.PROPERTY_OUTPUT_SAMPLE_RATE)?.toIntOrNull() ?: 44100
        cachedOutputLatencyMs = (frames * 1000L) / rate
        Log.i("MobBridge", "audio output latency: ${cachedOutputLatencyMs}ms (frames=$frames rate=$rate)")
        return cachedOutputLatencyMs
    }

    // Minimal WAV chunk walker. Handles the canonical RIFF/WAVE format with
    // any number of intermediate chunks (LIST, INFO, etc.) between `fmt ` and
    // `data`. Returns the raw PCM data + sample rate + channel count, or null
    // if the file isn't a 16-bit PCM WAV.
    // WAV header info — the bare minimum needed to open an AudioTrack
    // and seek to the PCM data. We deliberately do NOT keep the PCM
    // bytes in memory; for multi-MB stems that'd be wasteful. Instead
    // we cache this little record and stream from disk at play time.
    private data class WavInfo(
        val sampleRate: Int,
        val channels: Int,
        val dataOffset: Long,
        val dataLength: Long,
    )

    private fun decodeWavHeader(path: String): WavInfo? {
        val file = java.io.File(path)
        if (!file.exists()) return null

        val raf = java.io.RandomAccessFile(file, "r")
        try {
            val riff = ByteArray(12)
            if (raf.read(riff) < 12) return null
            if (String(riff, 0, 4) != "RIFF") return null
            if (String(riff, 8, 4) != "WAVE") return null

            var sampleRate = 0
            var channels = 0
            var bitsPerSample = 0

            while (raf.filePointer < file.length() - 8) {
                val hdr = ByteArray(8)
                if (raf.read(hdr) < 8) return null
                val tag = String(hdr, 0, 4)
                val sz = ((hdr[4].toInt() and 0xff)) or
                    ((hdr[5].toInt() and 0xff) shl 8) or
                    ((hdr[6].toInt() and 0xff) shl 16) or
                    ((hdr[7].toInt() and 0xff) shl 24)

                when (tag) {
                    "fmt " -> {
                        val fmt = ByteArray(sz)
                        if (raf.read(fmt) < sz) return null
                        channels = (fmt[2].toInt() and 0xff) or
                            ((fmt[3].toInt() and 0xff) shl 8)
                        sampleRate = ((fmt[4].toInt() and 0xff)) or
                            ((fmt[5].toInt() and 0xff) shl 8) or
                            ((fmt[6].toInt() and 0xff) shl 16) or
                            ((fmt[7].toInt() and 0xff) shl 24)
                        bitsPerSample = (fmt[14].toInt() and 0xff) or
                            ((fmt[15].toInt() and 0xff) shl 8)
                    }
                    "data" -> {
                        if (bitsPerSample != 16 || channels !in 1..2) return null
                        return WavInfo(sampleRate, channels, raf.filePointer, sz.toLong())
                    }
                    else -> raf.seek(raf.filePointer + sz)
                }
            }
            return null
        } finally {
            raf.close()
        }
    }

    @JvmStatic
    fun audio_play_at(pid: Long, path: String, optsJson: String, atWallMsStr: String) {
        val atWallMs = atWallMsStr.toLongOrNull() ?: return

        // One background thread per scheduled note. The thread sleeps
        // until the target moment (minus the device's measured output
        // latency), then writes the entire audio buffer to a freshly
        // created AudioTrack. The audio hardware clock then fires the
        // samples at its sample rate, giving us sub-buffer-tick accuracy
        // from the moment the write completes.
        //
        // Why not stream silence ahead of time on the audio thread? Mid-
        // range Android devices struggle when many AudioTracks are
        // simultaneously feeding silence chunks — buffer-underrun
        // glitches result. This "sleep, then write the audio in one shot"
        // approach trades ~10–20 ms of scheduler jitter on each note's
        // start for clean playback. For multi-device sync within a single
        // device class (e.g. two Motos), they share the same jitter
        // distribution and still line up.
        warmUpAudio()

        Thread {
            android.os.Process.setThreadPriority(android.os.Process.THREAD_PRIORITY_AUDIO)
            var track: AudioTrack? = null
            var raf: java.io.RandomAccessFile? = null
            try {
                val opts = org.json.JSONObject(optsJson)
                val volume = opts.optDouble("volume", 1.0).toFloat()

                val info = wavCache.getOrPut(path) {
                    decodeWavHeader(path) ?: run {
                        Log.w("MobBridge", "audio_play_at: cannot decode $path")
                        return@Thread
                    }
                }

                // Coarse sleep + fine busy-wait. Thread.sleep accuracy is
                // ~5–10 ms even at audio priority — enough to be audible.
                // Sleep until ~3 ms before target, then spin to hit the
                // exact moment.
                val target = atWallMs - outputLatencyMs()
                val coarseSleep = target - System.currentTimeMillis() - 3L
                if (coarseSleep > 0) Thread.sleep(coarseSleep)
                while (System.currentTimeMillis() < target) {
                    // Busy-wait the final ~3 ms.
                }

                val channelMask = if (info.channels == 1) {
                    AudioFormat.CHANNEL_OUT_MONO
                } else {
                    AudioFormat.CHANNEL_OUT_STEREO
                }
                val minBuf = AudioTrack.getMinBufferSize(
                    info.sampleRate, channelMask, AudioFormat.ENCODING_PCM_16BIT,
                )
                // ~160 ms of headroom in the track buffer. STREAM mode
                // lets the feeder loop write() block naturally when the
                // buffer is full — no manual chunking math needed.
                val bufferSize = minBuf * 16

                track = AudioTrack.Builder()
                    .setAudioAttributes(
                        AudioAttributes.Builder()
                            .setUsage(AudioAttributes.USAGE_MEDIA)
                            .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                            .build(),
                    )
                    .setAudioFormat(
                        AudioFormat.Builder()
                            .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                            .setSampleRate(info.sampleRate)
                            .setChannelMask(channelMask)
                            .build(),
                    )
                    .setBufferSizeInBytes(bufferSize)
                    .setTransferMode(AudioTrack.MODE_STREAM)
                    .build()

                track.setVolume(volume)
                track.play()
                synchronized(scheduledTracks) { scheduledTracks.add(track) }

                // Stream PCM from disk in 64 KB chunks. `write()` blocks
                // when the track's internal buffer is full, which is
                // exactly the backpressure we want — the audio hardware
                // drains at its sample rate, the feeder writes only as
                // fast as the device consumes.
                raf = java.io.RandomAccessFile(path, "r")
                raf.seek(info.dataOffset)
                val chunk = ByteArray(64 * 1024)
                var remaining = info.dataLength
                while (remaining > 0) {
                    val toRead = minOf(chunk.size.toLong(), remaining).toInt()
                    val read = raf.read(chunk, 0, toRead)
                    if (read <= 0) break
                    val written = track.write(chunk, 0, read)
                    if (written <= 0) break
                    remaining -= written
                }
            } catch (e: Exception) {
                Log.e("MobBridge", "audio_play_at failed: ${e.message}", e)
            } finally {
                try { raf?.close() } catch (_: Exception) {}
                if (track != null) {
                    try { track!!.stop(); track!!.release() } catch (_: Exception) {}
                    synchronized(scheduledTracks) { scheduledTracks.remove(track) }
                }
            }
        }.apply {
            isDaemon = true
            name = "MobAudioPlayAt"
            start()
        }
    }

    @JvmStatic
    fun audio_stop_playback() {
        // Stop the legacy MediaPlayer path (used by audio_play for short
        // tones) AND the scheduled AudioTrack path (used by audio_play_at
        // for full-song streams). Earlier this function bailed early
        // with `audioPlayer ?: return` when no MediaPlayer was active,
        // leaving scheduled tracks running.
        audioPlayer?.let { p ->
            audioPlayer = null
            playbackPath = null
            try { p.stop(); p.release() } catch (_: Exception) {}
        }
        synchronized(scheduledTracks) {
            for (t in scheduledTracks) {
                try { t.stop(); t.release() } catch (_: Exception) {}
            }
            scheduledTracks.clear()
        }
    }

    @JvmStatic
    fun audio_set_volume(volStr: String) {
        val vol = volStr.toFloatOrNull() ?: 1.0f
        audioPlayer?.setVolume(vol, vol)
        synchronized(scheduledTracks) {
            for (t in scheduledTracks) {
                try { t.setVolume(vol) } catch (_: Exception) {}
            }
        }
    }

    // ── Storage ───────────────────────────────────────────────────────────
    @JvmStatic
    fun storage_dir(type: String): String? {
        val ctx = activityRef?.get() ?: return null
        return when (type) {
            "temp"        -> ctx.cacheDir.absolutePath + "/mob_temp"
            "documents"   -> ctx.filesDir.absolutePath + "/documents"
            "cache"       -> ctx.cacheDir.absolutePath
            "app_support" -> ctx.filesDir.absolutePath
            "icloud"      -> null
            else          -> null
        }.also { path -> path?.let { java.io.File(it).mkdirs() } }
    }

    @JvmStatic
    fun storage_external_files_dir(type: String): String? {
        val ctx = activityRef?.get() ?: return null
        val envType = when (type) {
            "documents"  -> android.os.Environment.DIRECTORY_DOCUMENTS
            "pictures"   -> android.os.Environment.DIRECTORY_PICTURES
            "movies"     -> android.os.Environment.DIRECTORY_MOVIES
            "music"      -> android.os.Environment.DIRECTORY_MUSIC
            "downloads"  -> android.os.Environment.DIRECTORY_DOWNLOADS
            "dcim"       -> android.os.Environment.DIRECTORY_DCIM
            else         -> android.os.Environment.DIRECTORY_DOCUMENTS
        }
        return ctx.getExternalFilesDir(envType)?.absolutePath
    }

    @JvmStatic
    fun storage_save_to_media_store(pid: Long, path: String, type: String) {
        val ctx = activityRef?.get() ?: run {
            nativeDeliverAtom3(pid, "storage", "error", "no_context")
            return
        }
        val file = java.io.File(path)
        val ext  = file.extension.lowercase()
        val mimeType = when {
            type == "image" || ext in listOf("jpg","jpeg","png","gif","webp","heic") -> "image/*"
            type == "video" || ext in listOf("mp4","mov","m4v","avi","mkv")          -> "video/*"
            type == "audio" || ext in listOf("m4a","mp3","aac","wav","flac","ogg")   -> "audio/*"
            else -> "*/*"
        }
        val collection = when {
            mimeType.startsWith("image") -> android.provider.MediaStore.Images.Media.getContentUri(
                android.provider.MediaStore.VOLUME_EXTERNAL_PRIMARY)
            mimeType.startsWith("video") -> android.provider.MediaStore.Video.Media.getContentUri(
                android.provider.MediaStore.VOLUME_EXTERNAL_PRIMARY)
            mimeType.startsWith("audio") -> android.provider.MediaStore.Audio.Media.getContentUri(
                android.provider.MediaStore.VOLUME_EXTERNAL_PRIMARY)
            else -> android.provider.MediaStore.Files.getContentUri(
                android.provider.MediaStore.VOLUME_EXTERNAL_PRIMARY)
        }
        try {
            val values = android.content.ContentValues().apply {
                put(android.provider.MediaStore.MediaColumns.DISPLAY_NAME, file.name)
                put(android.provider.MediaStore.MediaColumns.MIME_TYPE, mimeType)
                put(android.provider.MediaStore.MediaColumns.IS_PENDING, 1)
            }
            val uri = ctx.contentResolver.insert(collection, values)
                ?: throw Exception("insert returned null")
            ctx.contentResolver.openOutputStream(uri)?.use { out ->
                file.inputStream().use { it.copyTo(out) }
            }
            values.clear()
            values.put(android.provider.MediaStore.MediaColumns.IS_PENDING, 0)
            ctx.contentResolver.update(uri, values, null, null)
            val json = org.json.JSONArray().apply {
                put(org.json.JSONObject().put("path", path))
            }.toString()
            nativeDeliverFileResult(pid, "storage", "saved_to_library", json)
        } catch (e: Exception) {
            nativeDeliverAtom3(pid, "storage", "error", "save_failed")
        }
    }

    // ── Camera preview ────────────────────────────────────────────────────
    internal var previewCameraProvider: ProcessCameraProvider? = null

    @JvmStatic
    fun camera_start_preview(pid: Long, optsJson: String) {
        try {
            val facing = JSONObject(optsJson).optString("facing", "back")
            _previewFacing.value = facing
        } catch (_: Exception) {}
    }

    @JvmStatic
    fun camera_stop_preview() {
        _previewFacing.value = null
        previewCameraProvider?.unbindAll()
        previewCameraProvider = null
    }

    private val _previewFacing = mutableStateOf<String?>(null)
    val previewFacing: State<String?> get() = _previewFacing

    // ── Alerts / action sheets / toasts ───────────────────────────────────

    @JvmStatic
    fun alert_show(title: String, message: String, buttonsJson: String) {
        val activity = activityRef?.get() ?: return
        val buttons = parseButtonsJson(buttonsJson)
        activity.runOnUiThread {
            val builder = android.app.AlertDialog.Builder(activity)
            if (title.isNotEmpty()) builder.setTitle(title)
            if (message.isNotEmpty()) builder.setMessage(message)
            val positives = buttons.filter { it["style"] != "cancel" }
            val cancels   = buttons.filter { it["style"] == "cancel" }
            positives.firstOrNull()?.let { btn ->
                val action = btn["action"] ?: "dismiss"
                builder.setPositiveButton(btn["label"]) { _, _ -> nativeDeliverAlertAction(action) }
            }
            positives.getOrNull(1)?.let { btn ->
                val action = btn["action"] ?: "dismiss"
                builder.setNeutralButton(btn["label"]) { _, _ -> nativeDeliverAlertAction(action) }
            }
            cancels.firstOrNull()?.let { btn ->
                val action = btn["action"] ?: "dismiss"
                builder.setNegativeButton(btn["label"]) { _, _ -> nativeDeliverAlertAction(action) }
            }
            builder.setOnCancelListener { nativeDeliverAlertAction("dismiss") }
            builder.show()
        }
    }

    @JvmStatic
    fun action_sheet_show(title: String, buttonsJson: String) {
        val activity = activityRef?.get() ?: return
        val buttons = parseButtonsJson(buttonsJson)
        val nonCancel = buttons.filter { it["style"] != "cancel" }
        val cancel    = buttons.firstOrNull { it["style"] == "cancel" }
        val labels    = nonCancel.map { it["label"] ?: "" }.toTypedArray()
        activity.runOnUiThread {
            val builder = android.app.AlertDialog.Builder(activity)
            if (title.isNotEmpty()) builder.setTitle(title)
            builder.setItems(labels) { _, which ->
                val action = nonCancel[which]["action"] ?: "dismiss"
                nativeDeliverAlertAction(action)
            }
            cancel?.let { btn ->
                val action = btn["action"] ?: "dismiss"
                builder.setNegativeButton(btn["label"]) { _, _ -> nativeDeliverAlertAction(action) }
            }
            builder.setOnCancelListener { nativeDeliverAlertAction("dismiss") }
            builder.show()
        }
    }

    @JvmStatic
    fun toast_show(message: String, duration: String) {
        val activity = activityRef?.get() ?: return
        activity.runOnUiThread {
            val dur = if (duration == "long") android.widget.Toast.LENGTH_LONG
                      else android.widget.Toast.LENGTH_SHORT
            android.widget.Toast.makeText(activity, message, dur).show()
        }
    }

    private fun parseButtonsJson(json: String): List<Map<String, String>> {
        return try {
            val arr = org.json.JSONArray(json)
            (0 until arr.length()).map { i ->
                val obj = arr.getJSONObject(i)
                mapOf("label"  to obj.optString("label"),
                      "style"  to obj.optString("style"),
                      "action" to obj.optString("action"))
            }
        } catch (e: Exception) { emptyList() }
    }

    // ── WebView ────────────────────────────────────────────────────────────
    @Volatile var webView: android.webkit.WebView? = null

    @JvmStatic
    fun webview_eval_js(code: String) {
        val wv = webView ?: return
        activityRef?.get()?.runOnUiThread { wv.evaluateJavascript(code, null) }
    }

    @JvmStatic
    fun webview_post_message(json: String) {
        val escaped = json.replace("\\", "\\\\").replace("'", "\\'")
        webview_eval_js("window.mob&&window.mob._dispatch('$escaped')")
    }

    @JvmStatic
    fun webview_can_go_back(): Boolean {
        val wv = webView ?: return false
        val latch = java.util.concurrent.CountDownLatch(1)
        var result = false
        activityRef?.get()?.runOnUiThread {
            result = wv.canGoBack()
            latch.countDown()
        } ?: latch.countDown()
        latch.await(1, java.util.concurrent.TimeUnit.SECONDS)
        return result
    }

    @JvmStatic
    fun webview_go_back() {
        val wv = webView ?: return
        activityRef?.get()?.runOnUiThread { wv.goBack() }
    }

    // ── Motion sensors ─────────────────────────────────────────────────────
    private var sensorManager: SensorManager? = null
    private var sensorListener: SensorEventListener? = null
    private var motionPid: Long = 0
    private var accelData = floatArrayOf(0f, 0f, 0f)
    private var gyroData  = floatArrayOf(0f, 0f, 0f)
    private var magData   = floatArrayOf(0f, 0f, 0f)
    private var headingDeg = -1.0   // <0 => unavailable; delivered as nil
    private var hasMag = false

    // `spec` is "<interval>" or "<interval>,magnetometer" — the sensor request is
    // encoded in the string by nif_motion_start (the JNI signature stays
    // (JLjava/lang/String;)V). We only register the magnetometer + rotation-vector
    // when the app asked for it, so a plain accel/gyro consumer never pays the
    // extra sensor cost nor gets a 5-key map it didn't request.
    @JvmStatic
    fun motion_start(pid: Long, spec: String) {
        motionPid = pid
        val parts = spec.split(",")
        val intervalMs = parts.getOrNull(0)?.toLongOrNull() ?: 100L
        val wantMag = parts.contains("magnetometer")
        val activity = activityRef?.get() ?: return
        val sm = activity.getSystemService(android.content.Context.SENSOR_SERVICE) as SensorManager
        sensorManager = sm
        // hasMag drives the map shape only when the caller wanted the compass:
        // requested + hardware => real mag/heading; requested + no hardware =>
        // NaN mag / heading -1 sentinels (the native layer maps them to nil) so
        // the mag/heading keys are always present when :magnetometer was asked for.
        hasMag = wantMag && sm.getDefaultSensor(Sensor.TYPE_MAGNETIC_FIELD) != null
        val rot = FloatArray(9)
        val orientation = FloatArray(3)
        val listener = object : SensorEventListener {
            var lastSendMs = 0L
            override fun onSensorChanged(event: SensorEvent) {
                when (event.sensor.type) {
                    Sensor.TYPE_ACCELEROMETER  -> accelData = event.values.copyOf()
                    Sensor.TYPE_GYROSCOPE      -> gyroData  = event.values.copyOf()
                    Sensor.TYPE_MAGNETIC_FIELD -> magData   = event.values.copyOf()
                    Sensor.TYPE_ROTATION_VECTOR -> {
                        SensorManager.getRotationMatrixFromVector(rot, event.values)
                        SensorManager.getOrientation(rot, orientation)
                        var az = Math.toDegrees(orientation[0].toDouble())
                        if (az < 0.0) az += 360.0
                        headingDeg = az
                    }
                }
                val now = System.currentTimeMillis()
                if (now - lastSendMs >= intervalMs) {
                    lastSendMs = now
                    if (wantMag) {
                        val nan = Double.NaN
                        nativeDeliverMotionMag(pid,
                            accelData[0].toDouble(), accelData[1].toDouble(), accelData[2].toDouble(),
                            gyroData[0].toDouble(),  gyroData[1].toDouble(),  gyroData[2].toDouble(),
                            if (hasMag) magData[0].toDouble() else nan,
                            if (hasMag) magData[1].toDouble() else nan,
                            if (hasMag) magData[2].toDouble() else nan,
                            if (hasMag) headingDeg else -1.0, now)
                    } else {
                        nativeDeliverMotion(pid,
                            accelData[0].toDouble(), accelData[1].toDouble(), accelData[2].toDouble(),
                            gyroData[0].toDouble(),  gyroData[1].toDouble(),  gyroData[2].toDouble(),
                            now)
                    }
                }
            }
            override fun onAccuracyChanged(sensor: Sensor, accuracy: Int) {}
        }
        sensorListener = listener
        sm.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)?.let {
            sm.registerListener(listener, it, SensorManager.SENSOR_DELAY_NORMAL)
        }
        sm.getDefaultSensor(Sensor.TYPE_GYROSCOPE)?.let {
            sm.registerListener(listener, it, SensorManager.SENSOR_DELAY_NORMAL)
        }
        if (hasMag) {
            sm.getDefaultSensor(Sensor.TYPE_MAGNETIC_FIELD)?.let {
                sm.registerListener(listener, it, SensorManager.SENSOR_DELAY_NORMAL)
            }
            sm.getDefaultSensor(Sensor.TYPE_ROTATION_VECTOR)?.let {
                sm.registerListener(listener, it, SensorManager.SENSOR_DELAY_NORMAL)
            }
        }
    }

    @JvmStatic
    fun motion_stop() {
        sensorListener?.let { sensorManager?.unregisterListener(it) }
        sensorListener = null
    }

    // scanner_scan / handleScanResult moved to the mob_scanner plugin
    // (io.mob.scanner.MobScannerBridge + MobScannerActivity).


    // notify_schedule / notify_cancel / notify_register_push moved to the
    // mob_notify plugin (io.mob.notify.MobNotifyBridge); shared delivery state
    // lives in the generated io.mob.plugin.MobNotifyHub. The channel id +
    // delivery thunks/receiver stay host-side (delivery is core/host-owned).
    private const val PERM_REQUEST_CODE = 9001

    @JvmStatic
    fun setLaunchNotification(json: String?) {
        nativeSetLaunchNotification(json)
    }

    /**
     * Called from nif_safe_area via JNI — returns [top, right, bottom, left] in dp.
     * Reads the window's system bar insets on the UI thread.
     */
    @JvmStatic
    fun getSafeArea(): FloatArray {
        val activity = activityRef?.get() ?: return FloatArray(4)
        val density = activity.resources.displayMetrics.density
        val result = FloatArray(4)
        val latch = java.util.concurrent.CountDownLatch(1)
        activity.runOnUiThread {
            val insets = activity.window.decorView.rootWindowInsets
            if (insets != null) {
                result[0] = insets.systemWindowInsetTop    / density
                result[1] = insets.systemWindowInsetRight  / density
                result[2] = insets.systemWindowInsetBottom / density
                result[3] = insets.systemWindowInsetLeft   / density
            }
            latch.countDown()
        }
        try { latch.await() } catch (e: InterruptedException) { Thread.currentThread().interrupt() }
        return result
    }

    /** Called from nif_haptic via JNI — fires haptic feedback on the UI thread. */
    @JvmStatic
    fun haptic(type: String) {
        activityRef?.get()?.let { activity ->
            activity.runOnUiThread {
                val view     = activity.window.decorView
                val constant = when (type) {
                    "light"   -> HapticFeedbackConstants.VIRTUAL_KEY
                    "medium"  -> HapticFeedbackConstants.CLOCK_TICK
                    "heavy"   -> HapticFeedbackConstants.LONG_PRESS
                    "success" -> if (Build.VERSION.SDK_INT >= 30) HapticFeedbackConstants.CONFIRM
                                 else HapticFeedbackConstants.CLOCK_TICK
                    "error"   -> if (Build.VERSION.SDK_INT >= 30) HapticFeedbackConstants.REJECT
                                 else HapticFeedbackConstants.LONG_PRESS
                    "warning" -> HapticFeedbackConstants.CLOCK_TICK
                    else      -> HapticFeedbackConstants.VIRTUAL_KEY
                }
                @Suppress("DEPRECATION")
                view.performHapticFeedback(constant, HapticFeedbackConstants.FLAG_IGNORE_GLOBAL_SETTING)
            }
        }
    }

    /**
     * Called from nif_torch via JNI — toggles the rear-camera torch on ("on") or
     * off (any other value). Uses CameraManager.setTorchMode, so no capture
     * session and no CAMERA permission are needed. No-op on a device with no
     * flash unit, and swallows the transient failures (torch in use / camera
     * unavailable) rather than crashing the caller.
     */
    @JvmStatic
    fun torch(state: String) {
        val activity = activityRef?.get() ?: return
        val cm = activity.getSystemService(Context.CAMERA_SERVICE) as? CameraManager ?: return
        try {
            val camId = cm.cameraIdList.firstOrNull { id ->
                cm.getCameraCharacteristics(id).get(CameraCharacteristics.FLASH_INFO_AVAILABLE) == true
            } ?: return
            cm.setTorchMode(camId, state == "on")
        } catch (e: Exception) {
            Log.w("MobBridge", "torch($state) failed: ${e.message}")
        }
    }

    // ── Text-to-speech ──────────────────────────────────────────────────────
    // TextToSpeech initializes asynchronously; we keep one engine alive and
    // queue the first utterance until onInit fires.
    private var tts: TextToSpeech? = null
    private var ttsReady = false
    private var ttsPending: Pair<String, String>? = null

    /** Called from nif_tts_speak via JNI — speaks text via TextToSpeech.
     *  optsJson may carry {"rate":Float,"pitch":Float,"voice":"en-US"} (all optional). */
    @JvmStatic
    fun ttsSpeak(text: String, optsJson: String) {
        val activity = activityRef?.get() ?: return
        activity.runOnUiThread {
            if (tts == null) {
                tts = TextToSpeech(activity.applicationContext) { status ->
                    ttsReady = status == TextToSpeech.SUCCESS
                    val pending = ttsPending
                    ttsPending = null
                    if (ttsReady && pending != null) speakNow(pending.first, pending.second)
                }
            }
            if (ttsReady) speakNow(text, optsJson) else ttsPending = text to optsJson
        }
    }

    private fun speakNow(text: String, optsJson: String) {
        val engine = tts ?: return
        try {
            val opts = org.json.JSONObject(optsJson)
            if (opts.has("rate")) engine.setSpeechRate(opts.getDouble("rate").toFloat())
            if (opts.has("pitch")) engine.setPitch(opts.getDouble("pitch").toFloat())
            if (opts.has("voice"))
                engine.setLanguage(java.util.Locale.forLanguageTag(opts.getString("voice")))
        } catch (_: Exception) {
        }
        engine.speak(text, TextToSpeech.QUEUE_ADD, null, "mob_tts_${System.currentTimeMillis()}")
    }

    /** Called from nif_tts_stop via JNI — stops any in-progress speech immediately. */
    @JvmStatic
    fun ttsStop() {
        tts?.stop()
    }

    /** Called from nif_clipboard_put via JNI — writes text to the system clipboard. */
    @JvmStatic
    fun clipboardPut(text: String) {
        activityRef?.get()?.let { activity ->
            activity.runOnUiThread {
                val cm = activity.getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager
                cm.setPrimaryClip(ClipData.newPlainText("mob", text))
            }
        }
    }

    /**
     * Called from nif_clipboard_get via JNI — returns clipboard text or null.
     * Blocks the calling thread until the UI thread has read the clipboard.
     */
    @JvmStatic
    fun clipboardGet(): String? {
        val activity = activityRef?.get() ?: return null
        val result   = arrayOfNulls<String>(1)
        val latch    = java.util.concurrent.CountDownLatch(1)
        activity.runOnUiThread {
            try {
                val cm = activity.getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager
                result[0] = cm.primaryClip?.getItemAt(0)?.coerceToText(activity)?.toString()
            } finally {
                latch.countDown()
            }
        }
        try { latch.await() } catch (e: InterruptedException) { Thread.currentThread().interrupt() }
        return result[0]
    }

    /** Called from nif_share_text via JNI — opens the system share sheet. */
    @JvmStatic
    fun shareText(text: String) {
        activityRef?.get()?.let { activity ->
            activity.runOnUiThread {
                val intent = Intent(Intent.ACTION_SEND).apply {
                    type = "text/plain"
                    putExtra(Intent.EXTRA_TEXT, text)
                }
                activity.startActivity(Intent.createChooser(intent, null))
            }
        }
    }

    /** Called from nif_open_url via JNI — hands a URL to the OS to open in the
     *  default browser/handler. Fire-and-forget; failures are silently ignored. */
    @JvmStatic
    fun openUrl(url: String) {
        activityRef?.get()?.let { activity ->
            activity.runOnUiThread {
                try {
                    val intent = Intent(Intent.ACTION_VIEW, Uri.parse(url)).apply {
                        addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    }
                    activity.startActivity(intent)
                } catch (e: Exception) {
                    android.util.Log.w("MobBridge", "openUrl failed for $url: ${e.message}")
                }
            }
        }
    }

    /** Called from nif_open_settings via JNI — opens an OS settings screen.
     *  target is "app" | "notifications" | "exact_alarm". Fire-and-forget;
     *  failures are silently ignored. */
    @JvmStatic
    fun openSettings(target: String) {
        activityRef?.get()?.let { activity ->
            activity.runOnUiThread {
                try {
                    val pkgUri = Uri.parse("package:" + activity.packageName)
                    val intent = when (target) {
                        "notifications" ->
                            Intent(android.provider.Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                                .putExtra(
                                    android.provider.Settings.EXTRA_APP_PACKAGE,
                                    activity.packageName,
                                )
                        "exact_alarm" ->
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                                Intent(
                                    android.provider.Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM,
                                    pkgUri,
                                )
                            } else {
                                Intent(android.provider.Settings.ACTION_APPLICATION_DETAILS_SETTINGS, pkgUri)
                            }
                        else ->
                            Intent(android.provider.Settings.ACTION_APPLICATION_DETAILS_SETTINGS, pkgUri)
                    }
                    intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    activity.startActivity(intent)
                } catch (e: Exception) {
                    android.util.Log.w("MobBridge", "openSettings failed for $target: ${e.message}")
                }
            }
        }
    }

    /** Called from nif_audio_output_status via JNI — reads system audio config
     *  so Mob.Audio.output_status/0 can answer "is sound configured to play".
     *  Returns float[4] = [volume0..1, muted(0/1), routeCode, otherAudio(0/1)].
     *  routeCode: 1=speaker 2=headphones 3=bluetooth 4=receiver 0=none. */
    @JvmStatic
    fun audioOutputStatus(): FloatArray {
        val activity = activityRef?.get() ?: return FloatArray(4)
        val am = activity.getSystemService(Activity.AUDIO_SERVICE) as? AudioManager
            ?: return FloatArray(4)
        val max = am.getStreamMaxVolume(AudioManager.STREAM_MUSIC).toFloat()
        val cur = am.getStreamVolume(AudioManager.STREAM_MUSIC).toFloat()
        val volume = if (max > 0f) cur / max else 0f
        val muted =
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M &&
                am.isStreamMute(AudioManager.STREAM_MUSIC)
            ) {
                1f
            } else {
                0f
            }
        val other = if (am.isMusicActive) 1f else 0f
        // Best-effort active route: Android routes media to BT/wired when one
        // is connected, so pick the highest-priority connected output.
        var route = 1f // builtin speaker
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            var hasBt = false
            var hasWired = false
            for (d in am.getDevices(AudioManager.GET_DEVICES_OUTPUTS)) {
                when (d.type) {
                    android.media.AudioDeviceInfo.TYPE_BLUETOOTH_A2DP,
                    android.media.AudioDeviceInfo.TYPE_BLUETOOTH_SCO,
                    -> hasBt = true
                    android.media.AudioDeviceInfo.TYPE_WIRED_HEADPHONES,
                    android.media.AudioDeviceInfo.TYPE_WIRED_HEADSET,
                    android.media.AudioDeviceInfo.TYPE_USB_HEADSET,
                    -> hasWired = true
                }
            }
            route = if (hasBt) 3f else if (hasWired) 2f else 1f
        }
        return floatArrayOf(volume, muted, route, other)
    }

    /** Called from nif_audio_output_level via JNI — reads the actual output
     *  signal level so Mob.Audio.output_level/1 can tell live audio from
     *  silence. Meters Mob.Audio's OWN player session (`source` == "mob") with a
     *  short-lived Visualizer; RECORD_AUDIO is sufficient for an own-session tap.
     *
     *  Returns: float[2] = [rms_db, peak_db] on success, else a length-1 error
     *  code the NIF maps to an atom — 1 unsupported_on_platform, 2
     *  needs_record_audio, 3 not_playing.
     *
     *  "mix" (the global output mix) is unsupported: attaching a Visualizer to
     *  session 0 is privileged on modern Android (ERROR_NO_INIT for a normal
     *  app), so global device-audio capture lives in a separate
     *  MediaProjection-based plugin, not here. */
    @JvmStatic
    fun audioOutputLevel(source: String): FloatArray {
        if (source != "mob") return floatArrayOf(1f) // unsupported_on_platform
        val sessionId = audioPlayer?.audioSessionId ?: return floatArrayOf(3f) // not_playing
        return try {
            val v = android.media.audiofx.Visualizer(sessionId)
            try {
                v.measurementMode = android.media.audiofx.Visualizer.MEASUREMENT_MODE_PEAK_RMS
                v.captureSize = android.media.audiofx.Visualizer.getCaptureSizeRange()[1]
                v.enabled = true
                // Let the measurement window collect a few audio frames before
                // reading; an immediate read returns the silence sentinel.
                Thread.sleep(60)
                val m = android.media.audiofx.Visualizer.MeasurementPeakRms()
                val rc = v.getMeasurementPeakRms(m)
                v.enabled = false
                if (rc != android.media.audiofx.Visualizer.SUCCESS) {
                    floatArrayOf(2f) // needs_record_audio (most common measure failure)
                } else {
                    // mPeak / mRms are in millibels (1/100 dB).
                    floatArrayOf(m.mRms / 100f, m.mPeak / 100f)
                }
            } finally {
                v.release()
            }
        } catch (e: Throwable) {
            // Usually a SecurityException: RECORD_AUDIO not granted at runtime.
            android.util.Log.w("MobBridge", "audioOutputLevel($source) failed: ${e.message}")
            floatArrayOf(2f) // needs_record_audio
        }
    }
    // ── Mob.Peripheral.VendorUsb ─────────────────────────────────────────────
    //
    // Android USB host. Talks to USB devices over bulk endpoints — surfaced to
    // Elixir via Mob.Peripheral.VendorUsb. iOS NIF returns :unsupported (iOS has
    // no public USB-host API).
    //
    // State lives in this object (singleton). Sessions are integer handles
    // returned from open(); reused only after process restart.

    private const val ACTION_USB_PERMISSION = "com.example.mishka_mob.USB_PERMISSION"

    private data class UsbSession(
        val pid: Long,
        val device: UsbDevice,
        val connection: UsbDeviceConnection,
        val iface: UsbInterface,
        val epIn: UsbEndpoint?,
        val epOut: UsbEndpoint?,
        val running: AtomicBoolean = AtomicBoolean(true),
        @Volatile var readThread: Thread? = null,
        @Volatile var readChunkBytes: Int = 4096
    )

    private val usbSessions = ConcurrentHashMap<Int, UsbSession>()
    private val usbNextSession = AtomicInteger(1)
    private val usbPendingPermission =
        ConcurrentHashMap<String, MutableList<Long>>()
    private var usbReceiverRegistered = false

    @JvmStatic
    fun vendor_usb_list_devices(pid: Long, filterJson: String) {
        try {
            val ctx = activityRef?.get() ?: return
            val mgr = ctx.getSystemService(Context.USB_SERVICE) as? UsbManager ?: return

            val filter = try { JSONObject(filterJson) } catch (e: Exception) { JSONObject() }
            val wantVid = if (filter.has("vendor_id") && !filter.isNull("vendor_id")) {
                val v = filter.optInt("vendor_id", -1); if (v >= 0) v else null
            } else null
            val wantPid = if (filter.has("product_id") && !filter.isNull("product_id")) {
                val v = filter.optInt("product_id", -1); if (v >= 0) v else null
            } else null

            val arr = JSONArray()
            for (dev in mgr.deviceList.values) {
                if (wantVid != null && dev.vendorId != wantVid) continue
                if (wantPid != null && dev.productId != wantPid) continue
                arr.put(usbDeviceJson(dev))
            }
            nativeDeliverVendorUsbDevices(pid, arr.toString())
        } catch (e: Exception) {
            android.util.Log.w("MobBridge", "vendor_usb_list_devices failed: ${e.message}", e)
            nativeDeliverVendorUsbEvent(pid, -1, "error", "exception")
        }
    }

    @JvmStatic
    fun vendor_usb_request_permission(pid: Long, ref: String) {
        try {
            val ctx = activityRef?.get() ?: return
            val mgr = ctx.getSystemService(Context.USB_SERVICE) as? UsbManager ?: return
            val dev = mgr.deviceList[ref]
            if (dev == null) {
                // Device gone before we could prompt — emit a denied event so the
                // caller's state machine doesn't stall.
                nativeDeliverVendorUsbPermission(pid, false, """{"ref":"$ref"}""")
                return
            }

            if (mgr.hasPermission(dev)) {
                nativeDeliverVendorUsbPermission(pid, true, usbDeviceJson(dev).toString())
                return
            }

            usbPendingPermission.compute(ref) { _, existing ->
                (existing ?: mutableListOf()).also { it.add(pid) }
            }

            val flags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S)
                PendingIntent.FLAG_MUTABLE else 0
            val intent = PendingIntent.getBroadcast(
                ctx, 0, Intent(ACTION_USB_PERMISSION).setPackage(ctx.packageName), flags
            )
            mgr.requestPermission(dev, intent)
        } catch (e: Exception) {
            android.util.Log.w("MobBridge", "vendor_usb_request_permission failed: ${e.message}", e)
            nativeDeliverVendorUsbEvent(pid, -1, "error", "exception")
        }
    }

    @JvmStatic
    fun vendor_usb_open(pid: Long, optsJson: String) {
        try {
            val ctx = activityRef?.get() ?: return
            val mgr = ctx.getSystemService(Context.USB_SERVICE) as? UsbManager ?: return

            val opts = try { JSONObject(optsJson) } catch (e: Exception) {
                nativeDeliverVendorUsbEvent(pid, -1, "error", "bad_opts"); return
            }
            val ref = opts.optString("ref")
            val ifaceIdx = opts.optInt("interface", 0)
            val wantEpIn = if (opts.has("endpoint_in") && !opts.isNull("endpoint_in"))
                opts.getInt("endpoint_in") else null
            val wantEpOut = if (opts.has("endpoint_out") && !opts.isNull("endpoint_out"))
                opts.getInt("endpoint_out") else null

            val dev = mgr.deviceList[ref] ?: run {
                nativeDeliverVendorUsbEvent(pid, -1, "error", "device_gone"); return
            }
            if (!mgr.hasPermission(dev)) {
                nativeDeliverVendorUsbEvent(pid, -1, "error", "no_permission"); return
            }
            if (ifaceIdx < 0 || ifaceIdx >= dev.interfaceCount) {
                nativeDeliverVendorUsbEvent(pid, -1, "error", "bad_interface"); return
            }

            val conn = mgr.openDevice(dev) ?: run {
                nativeDeliverVendorUsbEvent(pid, -1, "error", "open_failed"); return
            }
            val iface = dev.getInterface(ifaceIdx)
            if (!conn.claimInterface(iface, true)) {
                conn.close()
                nativeDeliverVendorUsbEvent(pid, -1, "error", "interface_busy"); return
            }

            // Endpoint resolution: explicit user choice wins; otherwise pick the
            // first bulk IN/OUT we find on the interface.
            var epIn: UsbEndpoint? = null
            var epOut: UsbEndpoint? = null
            for (i in 0 until iface.endpointCount) {
                val ep = iface.getEndpoint(i)
                if (ep.type != UsbConstants.USB_ENDPOINT_XFER_BULK) continue
                if (ep.direction == UsbConstants.USB_DIR_IN) {
                    if (wantEpIn == null || wantEpIn == ep.address) epIn = epIn ?: ep
                } else {
                    if (wantEpOut == null || wantEpOut == ep.address) epOut = epOut ?: ep
                }
            }
            if (epIn == null && epOut == null) {
                conn.releaseInterface(iface); conn.close()
                nativeDeliverVendorUsbEvent(pid, -1, "error", "no_bulk_endpoints"); return
            }

            val sessionId = usbNextSession.getAndIncrement()
            val session = UsbSession(pid, dev, conn, iface, epIn, epOut)
            usbSessions[sessionId] = session
            nativeDeliverVendorUsbOpened(pid, sessionId, usbDeviceJson(dev).toString())
        } catch (e: Exception) {
            android.util.Log.w("MobBridge", "vendor_usb_open failed: ${e.message}", e)
            nativeDeliverVendorUsbEvent(pid, -1, "error", "exception")
        }
    }

    @JvmStatic
    fun vendor_usb_bulk_write(pid: Long, sessionId: Int, bytes: ByteArray, timeoutMs: Int) {
        try {
            val s = usbSessions[sessionId] ?: run {
                nativeDeliverVendorUsbEvent(pid, sessionId, "error", "no_session"); return
            }
            val ep = s.epOut ?: run {
                nativeDeliverVendorUsbEvent(pid, sessionId, "error", "no_out_endpoint"); return
            }

            // Run write off the caller thread — bulkTransfer can block for up to
            // timeoutMs and we don't want to block whatever Kotlin queue the NIF
            // call landed on. The NIF is already marked DIRTY_JOB_IO_BOUND.
            Thread {
                val written = try {
                    s.connection.bulkTransfer(ep, bytes, bytes.size, timeoutMs)
                } catch (e: Exception) {
                    nativeDeliverVendorUsbEvent(pid, sessionId, "error", "write_failed"); return@Thread
                }
                if (written < 0) {
                    nativeDeliverVendorUsbEvent(pid, sessionId, "error", "write_timeout")
                } else {
                    nativeDeliverVendorUsbWriteComplete(pid, sessionId, written)
                }
            }.apply { name = "MobUsbWrite-$sessionId" }.start()
        } catch (e: Exception) {
            android.util.Log.w("MobBridge", "vendor_usb_bulk_write failed: ${e.message}", e)
            nativeDeliverVendorUsbEvent(pid, -1, "error", "exception")
        }
    }

    @JvmStatic
    fun vendor_usb_start_reading(pid: Long, sessionId: Int, chunkBytes: Int) {
        try {
            val s = usbSessions[sessionId] ?: run {
                nativeDeliverVendorUsbEvent(pid, sessionId, "error", "no_session"); return
            }
            val ep = s.epIn ?: run {
                nativeDeliverVendorUsbEvent(pid, sessionId, "error", "no_in_endpoint"); return
            }
            if (s.readThread != null) return  // idempotent

            s.readChunkBytes = chunkBytes.coerceAtLeast(64)
            s.running.set(true)

            s.readThread = Thread {
                val maxPacket = ep.maxPacketSize
                val buf = ByteArray(maxOf(s.readChunkBytes, maxPacket))
                while (s.running.get()) {
                    val n = try {
                        s.connection.bulkTransfer(ep, buf, buf.size, 100)
                    } catch (e: Exception) {
                        if (s.running.get()) {
                            nativeDeliverVendorUsbEvent(pid, sessionId, "disconnected", "io_error")
                        }
                        break
                    }
                    if (n > 0) {
                        val out = if (n == buf.size) buf else buf.copyOf(n)
                        nativeDeliverVendorUsbData(pid, sessionId, out, n)
                    }
                    // n < 0 is a 100ms timeout — normal, just loop.
                }
            }.apply { name = "MobUsbRead-$sessionId"; isDaemon = true }
            s.readThread?.start()
        } catch (e: Exception) {
            android.util.Log.w("MobBridge", "vendor_usb_start_reading failed: ${e.message}", e)
            nativeDeliverVendorUsbEvent(pid, -1, "error", "exception")
        }
    }

    @JvmStatic
    fun vendor_usb_stop_reading(sessionId: Int) {
        try {
            val s = usbSessions[sessionId] ?: return
            s.running.set(false)
            s.readThread?.interrupt()
            s.readThread = null
        } catch (e: Exception) {
            android.util.Log.w("MobBridge", "vendor_usb_stop_reading failed: ${e.message}", e)
        }
    }

    @JvmStatic
    fun vendor_usb_close(sessionId: Int) {
        try {
            val s = usbSessions.remove(sessionId) ?: return
            val pid = s.pid
            s.running.set(false)
            try { s.readThread?.interrupt() } catch (_: Exception) {}
            try { s.connection.releaseInterface(s.iface) } catch (_: Exception) {}
            try { s.connection.close() } catch (_: Exception) {}
            nativeDeliverVendorUsbEvent(pid, sessionId, "closed", "ok")
        } catch (e: Exception) {
            android.util.Log.w("MobBridge", "vendor_usb_close failed: ${e.message}", e)
        }
    }

    // Helper: build the public `device` JSON shape used everywhere.
    private fun usbDeviceJson(dev: UsbDevice): JSONObject {
        return JSONObject().apply {
            put("vendor_id",    dev.vendorId)
            put("product_id",   dev.productId)
            put("manufacturer", dev.manufacturerName ?: JSONObject.NULL)
            put("product",      dev.productName      ?: JSONObject.NULL)
            put("serial",
                try { dev.serialNumber ?: JSONObject.NULL } catch (e: SecurityException) { JSONObject.NULL })
            put("ref",          dev.deviceName)
        }
    }

    // BroadcastReceiver for permission grants + hot-unplug. Registered once
    // from MobBridge.init via ensureUsbReceiver.
    private val usbReceiver = object : BroadcastReceiver() {
        override fun onReceive(ctx: Context, intent: Intent) {
            when (intent.action) {
                ACTION_USB_PERMISSION -> {
                    val dev: UsbDevice? = if (Build.VERSION.SDK_INT >= 33)
                        intent.getParcelableExtra(UsbManager.EXTRA_DEVICE, UsbDevice::class.java)
                    else
                        @Suppress("DEPRECATION") intent.getParcelableExtra(UsbManager.EXTRA_DEVICE)
                    val ref = dev?.deviceName ?: return
                    val granted = intent.getBooleanExtra(UsbManager.EXTRA_PERMISSION_GRANTED, false)
                    val waiters = usbPendingPermission.remove(ref) ?: return
                    val json = usbDeviceJson(dev).toString()
                    for (pid in waiters) {
                        nativeDeliverVendorUsbPermission(pid, granted, json)
                    }
                }
                UsbManager.ACTION_USB_DEVICE_DETACHED -> {
                    val dev: UsbDevice? = if (Build.VERSION.SDK_INT >= 33)
                        intent.getParcelableExtra(UsbManager.EXTRA_DEVICE, UsbDevice::class.java)
                    else
                        @Suppress("DEPRECATION") intent.getParcelableExtra(UsbManager.EXTRA_DEVICE)
                    val ref = dev?.deviceName ?: return
                    // Tear down any sessions on the now-departed device. Iterate
                    // a snapshot so close() can mutate the underlying map.
                    for ((sessionId, s) in usbSessions.toMap()) {
                        if (s.device.deviceName == ref) {
                            s.running.set(false)
                            try { s.readThread?.interrupt() } catch (_: Exception) {}
                            try { s.connection.releaseInterface(s.iface) } catch (_: Exception) {}
                            try { s.connection.close() } catch (_: Exception) {}
                            usbSessions.remove(sessionId)
                            nativeDeliverVendorUsbEvent(s.pid, sessionId, "disconnected", "detached")
                        }
                    }
                }
            }
        }
    }

    private fun ensureUsbReceiver(ctx: Context) {
        if (usbReceiverRegistered) return
        val filter = IntentFilter().apply {
            addAction(ACTION_USB_PERMISSION)
            addAction(UsbManager.ACTION_USB_DEVICE_DETACHED)
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            ctx.registerReceiver(usbReceiver, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            @Suppress("UnspecifiedRegisterReceiverFlag")
            ctx.registerReceiver(usbReceiver, filter)
        }
        usbReceiverRegistered = true
    }

    // Native callbacks — implemented in beam_jni.c → mob_deliver_vendor_usb_*.
    @JvmStatic external fun nativeDeliverVendorUsbDevices(pid: Long, json: String)
    @JvmStatic external fun nativeDeliverVendorUsbPermission(
        pid: Long, granted: Boolean, deviceJson: String)
    @JvmStatic external fun nativeDeliverVendorUsbOpened(
        pid: Long, sessionId: Int, deviceJson: String)
    @JvmStatic external fun nativeDeliverVendorUsbData(
        pid: Long, sessionId: Int, bytes: ByteArray, len: Int)
    @JvmStatic external fun nativeDeliverVendorUsbWriteComplete(
        pid: Long, sessionId: Int, bytesWritten: Int)
    @JvmStatic external fun nativeDeliverVendorUsbEvent(
        pid: Long, sessionId: Int, tag: String, reason: String)

}

// ── Composables ───────────────────────────────────────────────────────────────

// ── Native view component registry ───────────────────────────────────────────
// Register platform-native Composables by name at app startup. The name is the
// Elixir module with "Elixir." stripped and "." replaced with "_":
//   MyApp.ChartComponent → "MyApp_ChartComponent"
//
//   MobNativeViewRegistry.register("MyApp_ChartComponent") { props, send ->
//       ChartView(data = props["data"]) { index ->
//           send("tapped", mapOf("index" to index))
//       }
//   }

typealias MobNativeSend = (event: String, payload: Map<String, Any>) -> Unit
typealias MobNativeViewFactory = @Composable (props: Map<String, Any?>, send: MobNativeSend) -> Unit

object MobNativeViewRegistry {
    private val factories = mutableMapOf<String, MobNativeViewFactory>()

    fun register(name: String, factory: MobNativeViewFactory) {
        factories[name] = factory
    }

    @Composable
    fun render(node: MobNode) {
        val name = node.props["module"] as? String ?: return
        val factory = factories[name] ?: return
        val handle = (node.props["component_handle"] as? Number)?.toInt() ?: return
        val send: MobNativeSend = { event, payload ->
            try {
                val json = org.json.JSONObject(payload).toString()
                nativeDeliverComponentEvent(handle, event, json)
            } catch (_: Exception) {}
        }
        factory(node.props, send)
    }

    external fun nativeDeliverComponentEvent(handle: Int, event: String, payloadJson: String)
}

/** Renders a MobNode tree produced by Mob.Renderer. */
@Composable
fun RenderNode(node: MobNode, modifier: Modifier = Modifier) {
    val ox = floatProp(node.props, "offset_x") ?: 0f
    val oy = floatProp(node.props, "offset_y") ?: 0f
    if (ox != 0f || oy != 0f) {
        Box(modifier = Modifier.offset(x = ox.dp, y = oy.dp)) {
            RenderNodeInner(node, modifier)
        }
    } else {
        RenderNodeInner(node, modifier)
    }
}

// combinedClickable is still marked experimental in Compose Foundation; it is
// the only way to get a long press alongside a tap without hand-rolling a
// pointerInput gesture, and it has been stable in practice for years.
@OptIn(androidx.compose.foundation.ExperimentalFoundationApi::class)
@Composable
private fun RenderNodeInner(node: MobNode, modifier: Modifier) {
    // Apply on_tap as a clickable modifier for any node type except button —
    // button installs its own onClick via the Button composable. Mirrors iOS,
    // where most node types pick up onTapGesture via .ifLet(node.onTap).
    // ...and except text_field, which reads on_tap itself (see MobTextField):
    // a clickable wrapped round a text field CONSUMES the tap, so the field
    // never places its caret and never raises the keyboard.
    val tapHandle = intProp(node.props, "on_tap")
    // on_long_press is the touch equivalent of a right-click, and it is what a
    // context menu opens on. Mob.Renderer has always registered the handler
    // (renderer.ex ~356) and iOS has always implemented it
    // (MobRootView.swift ~70, .onLongPressGesture) — only this bridge was
    // missing it, which is why MishkaContextMenu's moduledoc claimed the
    // gesture did not exist at all and shipped without a trigger.
    val longPressHandle = intProp(node.props, "on_long_press")
    val wired = tapHandle != null || longPressHandle != null
    val tapModifier =
        if (wired &&
            node.type != "button" &&
            node.type != "text_field" &&
            // `anchored` reads on_tap itself, as its dismiss handler. A
            // clickable wrapped round it would swallow taps meant for the
            // trigger inside it.
            node.type != "anchored"
        ) {
            // combinedClickable, not clickable: it carries both, and a node may
            // legitimately want a tap AND a long press (open the row, or act on
            // it). Either handle may be null; Compose accepts a null onLongClick.
            modifier.combinedClickable(
                onClick = { tapHandle?.let { MobBridge.nativeSendTap(it) } },
                onLongClick =
                    longPressHandle?.let { handle -> { MobBridge.nativeSendTap(handle) } },
            )
        } else modifier
    val base = tapModifier.then(nodeModifier(node.props))
    // Track on-screen frame + set a testTag for any node carrying an :id, so the
    // agent can read positions (Mob.Test.element_frames) without a screenshot.
    val trackId = node.props["id"] as? String
    val m = if (trackId != null) base.then(MobBridge.frameTrackingModifier(trackId)) else base
    when (node.type) {
        "column" -> Column(modifier = m) {
            node.children.forEach { child ->
                val w = floatProp(child.props, "weight")
                RenderNode(child, if (w != null) Modifier.weight(w) else Modifier)
            }
        }
        "row" -> Row(modifier = m, verticalAlignment = rowAlignProp(node.props)) {
            node.children.forEach { child ->
                val w = floatProp(child.props, "weight")
                RenderNode(child, if (w != null) Modifier.weight(w) else Modifier)
            }
        }
        // Box defaults to fillMaxWidth (matching iOS .frame(maxWidth: .infinity))
        // when no explicit width is set; otherwise it uses the explicit
        // width applied via nodeModifier above.
        // contentAlignment derives from the "align" prop ("center" /
        // "top_leading" / etc.) — defaults to TopStart for back-compat.
        "box" -> {
            val hasWidth = floatProp(node.props, "width") != null
            // fill_width was never read here, so a Box could only be told to STOP
            // filling by pinning an exact width — which a pill cannot do, its
            // width being however wide its label is. Honouring the prop lets a
            // Box hug its content; the default stays fill, because every existing
            // component was written against it.
            val boxModifier = when (boolProp(node.props, "fill_width")) {
                true -> m.fillMaxWidth()
                false -> m
                else -> if (hasWidth) m else m.fillMaxWidth()
            }
            Box(modifier = boxModifier, contentAlignment = boxAlignProp(node.props)) {
                node.children.forEach { RenderNode(it) }
            }
        }
        "scroll" -> {
            val scrollState = rememberScrollState()
            val horizontal = node.props["axis"] == "horizontal"
            // Register by :id so Mob.Test.scroll_info/scroll_to can address it,
            // and record the measured viewport (ScrollState doesn't expose it).
            val id = node.props["id"] as? String
            val regMod: Modifier =
                if (id != null) {
                    val handle = MobBridge.scrollHandle(id)
                    handle.scrollState = scrollState
                    handle.horizontal = horizontal
                    Modifier.onGloballyPositioned {
                        handle.viewportW = it.size.width
                        handle.viewportH = it.size.height
                    }
                } else {
                    Modifier
                }
            if (horizontal) {
                Row(modifier = m.then(regMod).horizontalScroll(scrollState)) {
                    node.children.forEach { RenderNode(it) }
                }
            } else {
                Column(modifier = m.then(regMod).verticalScroll(scrollState).imePadding()) {
                    node.children.forEach { RenderNode(it) }
                }
            }
        }
        "text"       -> MobText(node, m)
        "button"     -> MobButton(node, m)
        "tab_bar"    -> MobTabBar(node, m)
        "text_field" -> MobTextField(node, m)
        "toggle"     -> MobToggle(node, m)
        "slider"     -> MobSlider(node, m)
        "divider"    -> MobDivider(node, m)
        "spacer"     -> MobSpacer(node, m)
        "progress"   -> MobProgress(node, m)
        "image"      -> MobImage(node, m)
        "icon"       -> MobIcon(node, m)
        "lazy_list"  -> MobLazyList(node, m)
        "video"          -> MobVideoPlayer(node, m)
        "camera_preview" -> MobCameraPreview(node, m)
        "web_view"       -> MobWebView(node, m)
        // The registry's factories take no modifier, so a native view never
        // gets `m`. clip_width / clip_height go on a wrapper Box instead, and
        // only when one is set: an unclipped native view lays out as before.
        // propagateMinConstraints hands the parent's minimums on unchanged.
        // The two calls are different composition groups, so a clip crossing 1
        // remounts the native view, as on iOS.
        "native_view"    -> {
            val clip = mobFractionClip(node.props)
            if (clip == Modifier) MobNativeViewRegistry.render(node)
            else Box(modifier = clip, propagateMinConstraints = true) { MobNativeViewRegistry.render(node) }
        }
        "canvas"         -> MobCanvas(node, m)
        "gpu_view"       -> MobGpuView(node, m)
        "anchored"       -> MobAnchored(node, m)
    }
}

// ── anchored ─────────────────────────────────────────────────────────────────
//
// Exactly two children: [0] the ANCHOR (a popover's trigger), [1] the PANEL.
// The anchor renders in flow; the panel renders in its OWN window via
// androidx.compose.ui.window.Popup, so it OVERLAYS the page instead of taking a
// place in it. That is what the web does — its three headless engines set
// `position: fixed` and write viewport-space left/top — and it is the only
// arrangement no ancestor can defeat: a Box with corner_radius clips
// (nodeModifier, the `m.clip(shape)` below) and a vertical Scroll clips its main
// axis. An in-flow overlay inside either measures (0,0,0,0): invisible AND
// untappable, which is worse than the accordion it was meant to replace.
//
// Props (all read off THIS node, never off a child):
//
//   side              "top" | "right" | "bottom" | "left"    default "bottom"
//   align             "start" | "center" | "end"             default "center"
//   side_offset       dp gap between anchor and panel        default 0
//   align_offset      dp nudge along the align axis          default 0
//   panel_offset_x/y  dp raw nudge, applied last             default 0
//   flip              turn to the opposite side when the
//                     requested one has no room              default true
//   clamp             keep the panel inside the window       default true
//   edge_padding      dp kept clear of the window edges      default 8
//   panel_max_width   dp cap on the panel                    default screen - 2*edge
//   panel_max_height  dp cap on the panel                    default screen - 2*edge
//   focusable         let the panel take keyboard focus      default false
//
// NOT read: offset_x / offset_y. RenderNode wraps any node carrying those in a
// Box(Modifier.offset), which would move the ANCHOR, not the panel — hence the
// separate panel_offset_* names. Do not add them.
@Composable
private fun MobAnchored(node: MobNode, modifier: Modifier) {
    val anchor = node.children.getOrNull(0)
    val panel = node.children.getOrNull(1)

    // Closed (trigger alone) and pinned-open-with-no-trigger both degrade to a
    // plain Box, so the node keeps its :id, its testTag and its frame either way.
    if (panel == null) {
        Box(modifier = modifier) { anchor?.let { RenderNode(it) } }
        return
    }
    if (anchor == null) {
        Box(modifier = modifier) { RenderNode(panel) }
        return
    }

    val density = LocalDensity.current
    val cfg = LocalConfiguration.current
    // enableEdgeToEdge() is on, so the window spans the display and a bare 8dp
    // pad would let a panel land under the status bar. safeDrawing is added per
    // edge; it is zero on the axes that have no bar.
    val insets = WindowInsets.safeDrawing
    val ld = LocalLayoutDirection.current
    val edgeDp = floatProp(node.props, "edge_padding") ?: 8f
    val edgePx = with(density) { edgeDp.dp.roundToPx() }
    val displaySizePx = rememberRealDisplaySizePx()

    val provider =
        remember(node.props, density, insets, ld, cfg, displaySizePx) {
            MobAnchoredPositionProvider(
                side = node.props["side"] as? String ?: "bottom",
                align = node.props["align"] as? String ?: "center",
                sideOffset =
                    with(density) { (floatProp(node.props, "side_offset") ?: 0f).dp.roundToPx() },
                alignOffset =
                    with(density) { (floatProp(node.props, "align_offset") ?: 0f).dp.roundToPx() },
                nudgeX =
                    with(density) { (floatProp(node.props, "panel_offset_x") ?: 0f).dp.roundToPx() },
                nudgeY =
                    with(density) { (floatProp(node.props, "panel_offset_y") ?: 0f).dp.roundToPx() },
                padLeft = edgePx + insets.getLeft(density, ld),
                padTop = edgePx + insets.getTop(density),
                padRight = edgePx + insets.getRight(density, ld),
                padBottom = edgePx + insets.getBottom(density),
                flip = boolProp(node.props, "flip") ?: true,
                clamp = boolProp(node.props, "clamp") ?: true,
                // The DISPLAY, not windowSize. windowSize comes from
                // getWindowVisibleDisplayFrame, which under enableEdgeToEdge is
                // smaller than what is actually drawn — a trigger sitting over
                // the gesture bar counted as off-screen and its panel stopped
                // being clamped, landing at x=-65dp.
                //
                // Configuration was the first attempt at "the display" and is
                // still short of it below API 35, where screenHeightDp excludes
                // the status and navigation bars — 851dp of a 923dp screen on a
                // Pixel 6. A trigger at 858dp then reads as off-screen and the
                // same -65dp escape comes back, on that API and no other, which
                // is why it survived: an API 36 emulator clamps correctly and an
                // API 34 one does not. getRealMetrics is the actual panel size on
                // every API this app supports.
                screenWidth = displaySizePx.width,
                screenHeight = displaySizePx.height,
            )
        }

    // A Popup measures its content against the whole window, so a panel that
    // sets fill_width (MishkaPopover.panel/2 does by default) would be screen
    // wide and a long paragraph would never wrap short. Cap it here rather than
    // making every component carry a width.
    val maxW = (floatProp(node.props, "panel_max_width") ?: (cfg.screenWidthDp - 2f * edgeDp)).dp
    val maxH = (floatProp(node.props, "panel_max_height") ?: (cfg.screenHeightDp - 2f * edgeDp)).dp

    Box(modifier = modifier) {
        RenderNode(anchor)
        // `on_tap` on an anchored node means DISMISS, not "tap the anchor" —
        // RenderNodeInner skips its usual clickable branch for this type. The
        // BEAM still owns open/closed: the window does not close itself, it
        // reports the outside tap and the screen flips the assign, so the
        // -trigger-open / -panel tags never disagree with the state that drew
        // them. Without a handler an outside tap does nothing, which is what
        // shipped first and what the user reported.
        val dismiss = intProp(node.props, "on_tap")

        Popup(
            popupPositionProvider = provider,
            onDismissRequest = dismiss?.let { { MobBridge.nativeSendTap(it) } },
            properties =
                PopupProperties(
                    // focusable is what lets the window see a tap that lands
                    // outside it at all; without it dismissOnClickOutside can
                    // never fire.
                    focusable = boolProp(node.props, "focusable") ?: (dismiss != null),
                    dismissOnBackPress = false,
                    dismissOnClickOutside = dismiss != null,
                    // FALSE, deliberately. With clipping on, the window manager
                    // pins the popup inside the display whatever position it is
                    // given — so a panel whose anchor had scrolled far above the
                    // viewport (measured: anchor at y=-3658dp) was dragged back
                    // to y=94dp and sat there, following the user down the page.
                    // The position provider does the clamping instead, and only
                    // while the anchor is actually on screen.
                    clippingEnabled = false,
                ),
        ) {
            Box(modifier = Modifier.widthIn(max = maxW).heightIn(max = maxH)) { RenderNode(panel) }
        }
    }
}

// The web's positionPopup(), transliterated. All three headless engines carry a
// byte-identical copy: a main-axis-only flip when BOTH halves hold, then an
// unconditional clamp on both axes. `align` is never flipped, and there is no
// shift-along-align fallback.
//
// anchorBounds arrives as parentLayoutCoordinates.positionInWindow() + size;
// windowSize is getWindowVisibleDisplayFrame. The returned IntOffset becomes
// params.x/params.y with gravity = START|TOP.
/**
 * The physical panel size in pixels, system bars included.
 *
 * Neither of the obvious answers is this. `Configuration.screenWidthDp/HeightDp` drops
 * the status and navigation bars below API 35 but keeps them from 35 on, so the same
 * code reads two different screens depending on the device's API level. And
 * `getWindowVisibleDisplayFrame` is the visible frame, which under enableEdgeToEdge is
 * smaller than what is actually drawn. Anchored positioning needs the real surface: a
 * trigger drawn over the gesture bar is on screen, and its panel has to be clamped.
 */
@Composable
private fun rememberRealDisplaySizePx(): IntSize {
    val context = LocalContext.current
    return remember(context) {
        val metrics = android.util.DisplayMetrics()
        @Suppress("DEPRECATION")
        (context.getSystemService(android.content.Context.WINDOW_SERVICE) as android.view.WindowManager)
            .defaultDisplay
            .getRealMetrics(metrics)
        IntSize(metrics.widthPixels, metrics.heightPixels)
    }
}

private class MobAnchoredPositionProvider(
    private val side: String,
    private val align: String,
    private val sideOffset: Int,
    private val alignOffset: Int,
    private val nudgeX: Int,
    private val nudgeY: Int,
    private val padLeft: Int,
    private val padTop: Int,
    private val padRight: Int,
    private val padBottom: Int,
    private val flip: Boolean,
    private val clamp: Boolean,
    private val screenWidth: Int,
    private val screenHeight: Int,
) : PopupPositionProvider {
    override fun calculatePosition(
        anchorBounds: IntRect,
        windowSize: IntSize,
        layoutDirection: LayoutDirection,
        popupContentSize: IntSize,
    ): IntOffset {
        val vw = windowSize.width
        val vh = windowSize.height
        val pw = popupContentSize.width
        val ph = popupContentSize.height
        val rtl = layoutDirection == LayoutDirection.Rtl

        // Mirror once, up front, the way the web does with isRTL; everything
        // after this is absolute arithmetic.
        var s =
            if (!rtl) {
                side
            } else {
                when (side) {
                    "left" -> "right"
                    "right" -> "left"
                    else -> side
                }
            }
        val vertical = s == "top" || s == "bottom"
        val al =
            if (!rtl || !vertical) {
                align
            } else {
                when (align) {
                    "start" -> "end"
                    "end" -> "start"
                    else -> align
                }
            }
        val alOff = if (rtl && vertical) -alignOffset else alignOffset

        if (flip) {
            s =
                when (s) {
                    "bottom" ->
                        if (anchorBounds.bottom + sideOffset + ph > vh - padBottom &&
                            anchorBounds.top - sideOffset - ph > padTop
                        ) {
                            "top"
                        } else {
                            s
                        }
                    "top" ->
                        if (anchorBounds.top - sideOffset - ph < padTop &&
                            anchorBounds.bottom + sideOffset + ph < vh - padBottom
                        ) {
                            "bottom"
                        } else {
                            s
                        }
                    "right" ->
                        if (anchorBounds.right + sideOffset + pw > vw - padRight &&
                            anchorBounds.left - sideOffset - pw > padLeft
                        ) {
                            "left"
                        } else {
                            s
                        }
                    "left" ->
                        if (anchorBounds.left - sideOffset - pw < padLeft &&
                            anchorBounds.right + sideOffset + pw < vw - padRight
                        ) {
                            "right"
                        } else {
                            s
                        }
                    else -> s
                }
        }

        var x: Int
        var y: Int
        if (s == "top" || s == "bottom") {
            y =
                if (s == "bottom") {
                    anchorBounds.bottom + sideOffset
                } else {
                    anchorBounds.top - ph - sideOffset
                }
            // Note the sign asymmetry on "end": a positive align_offset pushes
            // the panel INWARD, exactly as the web engines do.
            x =
                when (al) {
                    "start" -> anchorBounds.left + alOff
                    "end" -> anchorBounds.right - pw - alOff
                    else -> anchorBounds.left + (anchorBounds.width - pw) / 2 + alOff
                }
        } else {
            x =
                if (s == "right") {
                    anchorBounds.right + sideOffset
                } else {
                    anchorBounds.left - pw - sideOffset
                }
            y =
                when (al) {
                    "start" -> anchorBounds.top + alOff
                    "end" -> anchorBounds.bottom - ph - alOff
                    else -> anchorBounds.top + (anchorBounds.height - ph) / 2 + alOff
                }
        }

        x += nudgeX
        y += nudgeY

        // Clamp only while the ANCHOR is on screen. Clamping unconditionally is
        // what made an open panel park itself at the top of the window and
        // follow the user down the page after its trigger had scrolled away —
        // measured: trigger at y=-3658dp, panel pinned at y=94dp and visible.
        // Off-screen anchor, off-screen panel; clippingEnabled then hides it,
        // which is what the web does when its reference scrolls out of view.
        val anchorOnScreen =
            anchorBounds.bottom > 0 && anchorBounds.top < screenHeight &&
                anchorBounds.right > 0 && anchorBounds.left < screenWidth

        if (clamp && anchorOnScreen) {
            // If the panel is wider than the room, the upper bound collapses to
            // the lower one and it pins flush at the leading edge — the edge
            // carrying the title. Same as the web's Math.min(Math.max(...)).
            x = x.coerceIn(padLeft, maxOf(padLeft, vw - pw - padRight))
            y = y.coerceIn(padTop, maxOf(padTop, vh - ph - padBottom))
        }
        return IntOffset(x, y)
    }
}

@Composable
private fun MobText(node: MobNode, modifier: Modifier) {
    val text          = node.props["text"] as? String ?: ""
    val color         = colorProp(node.props, "text_color")
    val fontSize      = sizeProp(node.props, "text_size")
    val fontWeight    = fontWeightProp(node.props)
    val fontStyle     = if (boolProp(node.props, "italic") == true) FontStyle.Italic else FontStyle.Normal
    val textAlign     = textAlignProp(node.props)
    val letterSpacing = floatProp(node.props, "letter_spacing")
    val lineHeightMul = floatProp(node.props, "line_height")
    val fontFamily    = fontFamilyProp(node.props, LocalContext.current)
    val tapHandle     = intProp(node.props, "on_tap")

    val resolvedLineHeight = if (lineHeightMul != null && fontSize != TextUnit.Unspecified)
        (lineHeightMul * fontSize.value).sp else TextUnit.Unspecified

    val tappableModifier = if (tapHandle != null)
        modifier.clickable { MobBridge.nativeSendTap(tapHandle) } else modifier

    // text_align is a no-op when the Text wraps to its content width — the
    // alignment only matters if the Text is wider than its content. Apply
    // fillMaxWidth in that case so center/right alignment behaves like iOS.
    val textModifier = if (textAlign != null && boolProp(node.props, "fill_width") != false &&
        floatProp(node.props, "width") == null) {
        tappableModifier.fillMaxWidth()
    } else tappableModifier

    // `max_lines` caps the line count and ellipsises the overflow. Unset means
    // unlimited, which is Compose's default and what every existing Text wants.
    //
    // It exists because of the failure mode when a Text is squeezed narrower
    // than its content: Compose wraps it CHARACTER BY CHARACTER, so a chip that
    // does not quite fit its row renders as a vertical stack of letters — "Ja",
    // "pa", "n" — rather than being clipped. A token that says "Japa…" is wrong
    // by a little; one that stacks letters vertically looks broken.
    val maxLines = intProp(node.props, "max_lines")?.takeIf { it > 0 } ?: Int.MAX_VALUE

    Text(
        text          = text,
        modifier      = textModifier,
        color         = color,
        fontSize      = fontSize,
        fontWeight    = fontWeight,
        fontStyle     = fontStyle,
        textAlign     = textAlign,
        lineHeight    = resolvedLineHeight,
        letterSpacing = letterSpacing?.sp ?: TextUnit.Unspecified,
        fontFamily    = fontFamily,
        maxLines      = maxLines,
        overflow      = if (maxLines == Int.MAX_VALUE) TextOverflow.Clip else TextOverflow.Ellipsis,
    )
}

@Composable
private fun MobButton(node: MobNode, modifier: Modifier) {
    val label       = node.props["text"] as? String ?: ""
    val tapHandle   = intProp(node.props, "on_tap")
    val bgColor     = colorProp(node.props, "background")
    val cornerRad   = floatProp(node.props, "corner_radius") ?: 0f

    val fillWidth = boolProp(node.props, "fill_width") ?: false

    val colors = if (bgColor != Color.Unspecified)
        ButtonDefaults.buttonColors(containerColor = bgColor)
    else
        ButtonDefaults.buttonColors()

    // fill_width and corner_radius are driven by Elixir props (set in component
    // defaults but overridable per-node). Shape overrides M3's stadium default.
    Button(
        onClick  = { tapHandle?.let { MobBridge.nativeSendTap(it) } },
        modifier = if (fillWidth) modifier.fillMaxWidth() else modifier,
        colors   = colors,
        shape    = RoundedCornerShape(cornerRad.dp),
    ) {
        val textColor = colorProp(node.props, "text_color")
        val fontSize  = sizeProp(node.props, "text_size")
        Text(text = label, color = textColor, fontSize = fontSize,
             maxLines = 1, overflow = TextOverflow.Ellipsis)
    }
}

@Composable
private fun MobTextField(node: MobNode, modifier: Modifier) {
    val changeHandle  = intProp(node.props, "on_change")
    val focusHandle   = intProp(node.props, "on_focus")
    val blurHandle    = intProp(node.props, "on_blur")
    val submitHandle  = intProp(node.props, "on_submit")
    val placeholder   = node.props["placeholder"] as? String ?: ""
    val keyboardController = LocalSoftwareKeyboardController.current

    val isSecure = boolProp(node.props, "secure") ?: false
    // `secure: true` overrides any explicit `keyboard:` choice — Compose's
    // PasswordVisualTransformation pairs naturally with KeyboardType.Password
    // (autocorrect off, no suggestions strip). Apps wanting numeric PINs that
    // still mask the input should layer their own masking on a Number keyboard.
    val keyboardType = if (isSecure) {
        KeyboardType.Password
    } else when (node.props["keyboard"] as? String) {
        "number"  -> KeyboardType.Number
        "decimal" -> KeyboardType.Decimal
        "email"   -> KeyboardType.Email
        "phone"   -> KeyboardType.Phone
        "url"     -> KeyboardType.Uri
        else      -> KeyboardType.Text
    }

    // `lines: n` makes the field multi-line and n rows tall — a textarea. The
    // return key then inserts a newline instead of submitting, which is what a
    // multi-line field has to do, so on_submit is only meaningful single-line.
    val lines = intProp(node.props, "lines") ?: 0
    val multiline = lines > 1

    val imeAction = when (node.props["return_key"] as? String) {
        "next"   -> ImeAction.Next
        "go"     -> ImeAction.Go
        "search" -> ImeAction.Search
        "send"   -> ImeAction.Send
        "done"   -> ImeAction.Done
        // An explicit Done would show a Done key that submits; Default keeps
        // Return for a newline on a multi-line field.
        else     -> if (multiline) ImeAction.Default else ImeAction.Done
    }

    // Elixir owns this value; the local copy exists only so typing feels instant.
    //
    // It used to be seeded with `remember(node.props["value"])`, which re-keys
    // only when that string CHANGES — so a keystroke Elixir rejected was
    // invisible, because the corrected value equalled the previous one and the
    // field went on showing what the BEAM had already discarded. Clamping a
    // number field to its max, or snapping a slider, both land there.
    //
    // Adopting `incoming` on every recomposition is not the fix either: a
    // recomposition caused by local typing still carries the PREVIOUS tree's
    // props, so that would erase the keystroke that triggered it. The epoch
    // advances exactly once per push from the BEAM, which is precisely when its
    // value became newer than ours.
    val incoming = node.props["value"] as? String ?: ""
    val epoch = LocalRenderEpoch.current
    var field by remember { mutableStateOf(TextFieldValue(incoming, TextRange(incoming.length))) }
    var seenEpoch by remember { mutableStateOf(-1) }

    if (epoch != seenEpoch) {
        seenEpoch = epoch
        // Only when it disagrees with what is on screen: an echo of our own text
        // must not move the caret, or editing mid-string would be impossible.
        if (incoming != field.text) {
            field = TextFieldValue(incoming, TextRange(incoming.length))
        }
    }

    // Only fill width when explicitly asked. The unconditional fillMaxWidth
    // we used to apply broke layouts like ImperialInput's row of three
    // text_fields — the first field swallowed all the row's width and the
    // siblings got 0 px (silently invisible).
    val fillWidth = boolProp(node.props, "fill_width") ?: false
    val tfModifier = if (fillWidth) modifier.fillMaxWidth() else modifier

    // `max_length` is the web's `maxlength`, and rejecting here rather than in
    // Elixir is not an optimisation — it is the only place a rejection can be
    // seen. When Elixir truncates an over-long value the result EQUALS the
    // previous value, so no new tree is pushed, `remember(props["value"])` does
    // not re-key, and the field goes on showing characters the BEAM discarded.
    // That is exactly how a 99/99/9999 date mask came to accept 999999999.
    val maxLength = intProp(node.props, "max_length") ?: 0

    // `caret: "end"` pins the insertion point to the end of the text, however
    // the field is tapped. A segmented code input needs it: the slots are drawn
    // from the value, so the highlighted slot is always the one after the last
    // character — but a tap on slot 1 would drop the caret at index 0 and the
    // next digits would land at the FRONT. Typing 23 into "1" gave "231" while
    // the highlight still pointed at slot 2. Ordinary fields leave this unset
    // and keep normal caret placement.
    val caretAtEnd = (node.props["caret"] as? String) == "end"

    // Style props used to be serialised and silently ignored: this composable
    // passed no `colors`, `shape` or `textStyle` at all, so every background,
    // text_color and border_color a component set on a TextField did nothing.
    // Components signalled `disabled` by withholding the change handler, which
    // stopped the BEAM hearing about edits but left the field editable and
    // focusable — it looked live and quietly went nowhere.
    val enabled = boolProp(node.props, "enabled") ?: true

    // `on_tap` on a TextField fires on EVERY tap of it, focused or not.
    //
    // on_focus is not enough on its own, and the difference is the whole reason
    // this exists: focus is an edge, so a field that already HAS focus reports
    // nothing when you tap it again. A combobox closed by tapping its backdrop
    // keeps the caret — so the next tap on the field, the obvious way to reopen
    // the list, did nothing at all and the control could only be opened by its
    // ▾. The user has to tap somewhere that steals focus first, which nobody
    // would guess.
    //
    // Observed on the INITIAL pass and never consumed, so the field still places
    // its own caret and shows its own keyboard exactly as before.
    // on_tap and NOT a new prop name: Mob.Renderer only turns {pid, tag} into a
    // handler for the names it knows — on_tap, on_change, on_focus, on_blur,
    // on_submit. Anything else is serialised as an ordinary prop, and a tuple is
    // not serialisable, so inventing `on_press` took the whole screen down.
    val pressHandle = intProp(node.props, "on_tap")

    val pressModifier =
        if (pressHandle == null) Modifier
        else Modifier.pointerInput(pressHandle) {
            awaitEachGesture {
                awaitFirstDown(requireUnconsumed = false, pass = PointerEventPass.Initial)
                MobBridge.nativeSendTap(pressHandle)
            }
        }

    // Material's filled TextField draws an INDICATOR LINE under the text. When
    // the caller has already drawn a box of its own — border_color plus a
    // non-zero border_width, which nodeModifier turns into a rounded outline —
    // that line lands INSIDE the outline as a second border in the same colour.
    // A web field is one box you type in; this looked like a box with a rule
    // drawn across its bottom.
    //
    // So it is suppressed exactly when the node draws its own border, and kept
    // otherwise: a field with no box of its own has nothing else marking its
    // bounds, and every component in the library relies on that.
    // `underline: false` says so outright, for a field sitting INSIDE someone
    // else's box — the number field's value slot, between its two steppers,
    // where the joined control draws the only border there should be.
    val drawsOwnBorder =
        longColorProp(node.props, "border_color") != null &&
            (floatProp(node.props, "border_width") ?: 0f) > 0f

    val wantsUnderline = boolProp(node.props, "underline") ?: !drawsOwnBorder

    val indicator =
        if (wantsUnderline) colorProp(node.props, "border_color") else Color.Transparent

    val fieldColors = TextFieldDefaults.colors(
        focusedTextColor        = colorProp(node.props, "text_color"),
        unfocusedTextColor      = colorProp(node.props, "text_color"),
        disabledTextColor       = colorProp(node.props, "text_color"),
        focusedContainerColor   = colorProp(node.props, "background"),
        unfocusedContainerColor = colorProp(node.props, "background"),
        disabledContainerColor  = colorProp(node.props, "background"),
        // The renderer only resolves colour tokens for a fixed set of prop
        // names (@color_props) and caret_color is not among them, so asking
        // for one here would always land on Unspecified. Following the text
        // colour is the useful behaviour anyway: a field whose text is
        // transparent — the OTP overlay — must not blink a cursor over the
        // boxes it is hiding behind.
        cursorColor             = colorProp(node.props, "text_color"),
        focusedIndicatorColor   = indicator,
        unfocusedIndicatorColor = indicator,
        disabledIndicatorColor  = indicator,
    )

    val alignment = when (node.props["text_align"] as? String) {
        "center" -> TextAlign.Center
        "end", "right" -> TextAlign.End
        else -> TextAlign.Start
    }

    val baseStyle = LocalTextStyle.current
    val fieldStyle = baseStyle.copy(
        textAlign = alignment,
        fontSize = sizeProp(node.props, "text_size").takeIf { it != TextUnit.Unspecified }
            ?: baseStyle.fontSize,
        fontFamily = fontFamilyProp(node.props, LocalContext.current) ?: baseStyle.fontFamily,
        color = colorProp(node.props, "text_color"),
    )

    // Tapping a text field makes Compose draw a selection HANDLE — the teardrop
    // below the caret — and that is drawn from LocalTextSelectionColors, which
    // `cursorColor` does not cover. On a field whose caret is pinned to the end
    // the handle is worse than ugly: it invites a drag that cannot do anything.
    // So a segmented input hides the handle and the selection wash along with
    // its cursor; every other field keeps the platform's own.
    val selectionColors =
        if (caretAtEnd) {
            TextSelectionColors(
                handleColor = Color.Transparent,
                backgroundColor = Color.Transparent,
            )
        } else {
            LocalTextSelectionColors.current
        }

    CompositionLocalProvider(LocalTextSelectionColors provides selectionColors) {
    TextField(
        value         = field,
        onValueChange = { new ->
            // Over-long input is dropped outright rather than accepted and
            // corrected later, which is what a web input with maxlength does.
            if (maxLength <= 0 || new.text.length <= maxLength) {
                val textChanged = new.text != field.text
                field = if (caretAtEnd) new.copy(selection = TextRange(new.text.length)) else new
                // A bare caret move is not a change; reporting one would spin
                // the BEAM on every tap into the field.
                if (textChanged) changeHandle?.let { MobBridge.nativeSendChangeStr(it, new.text) }
            }
        },
        placeholder   = { Text(placeholder) },
        modifier      = tfModifier
            .then(pressModifier)
            .onFocusChanged { state ->
                if (state.isFocused) {
                    // Focus arrives from the tap that positioned the caret, so
                    // the correction has to happen here too, not just on edit.
                    if (caretAtEnd) field = field.copy(selection = TextRange(field.text.length))
                    MobBridge.fieldFocusChanged(true)
                    focusHandle?.let { MobBridge.nativeSendFocus(it) }
                } else {
                    MobBridge.fieldFocusChanged(false)
                    blurHandle?.let { MobBridge.nativeSendBlur(it) }
                }
            },
        singleLine      = !multiline,
        minLines        = if (multiline) lines else 1,
        maxLines        = if (multiline) lines else 1,
        visualTransformation =
            if (isSecure) PasswordVisualTransformation() else VisualTransformation.None,
        keyboardOptions = KeyboardOptions(keyboardType = keyboardType, imeAction = imeAction),
        keyboardActions = KeyboardActions(onAny = {
            submitHandle?.let { MobBridge.nativeSendSubmit(it) }
            // dismiss for terminal actions; Next intentionally keeps keyboard open
            if (imeAction != ImeAction.Next) keyboardController?.hide()
        }),
        enabled   = enabled,
        colors    = fieldColors,
        textStyle = fieldStyle,
        // M3's filled field rounds its TOP corners only, so a caller that draws
        // a fully rounded box got square container corners peeking out of the
        // bottom two. Follow the node's own radius instead.
        shape     = RoundedCornerShape((floatProp(node.props, "corner_radius") ?: 0f).dp),
    )
    }
}

@Composable
private fun MobToggle(node: MobNode, modifier: Modifier) {
    val handle  = intProp(node.props, "on_change")
    val checked = boolProp(node.props, "value") ?: false
    val color   = colorProp(node.props, "color")
    val track   = colorProp(node.props, "track_color")
    // `color` tinted the THUMB alone, so a custom colour recoloured half the
    // control and left the track on the theme default — a two-tone switch nobody
    // asked for. `track_color` covers the other half. Each is applied only when
    // supplied, so an unset one keeps M3's default instead of being flattened to
    // Unspecified.
    val switchColors = when {
        color != Color.Unspecified && track != Color.Unspecified ->
            SwitchDefaults.colors(checkedThumbColor = color, checkedTrackColor = track)
        color != Color.Unspecified -> SwitchDefaults.colors(checkedThumbColor = color)
        track != Color.Unspecified -> SwitchDefaults.colors(checkedTrackColor = track)
        else -> SwitchDefaults.colors()
    }
    Row(modifier = modifier, verticalAlignment = Alignment.CenterVertically) {
        node.props["label"]?.let {
            Text(text = it as String, modifier = Modifier.weight(1f))
        }
        Switch(
            checked         = checked,
            onCheckedChange = { new -> handle?.let { MobBridge.nativeSendChangeBool(it, new) } },
            colors          = switchColors,
        )
    }
}

@Composable
private fun MobSlider(node: MobNode, modifier: Modifier) {
    val vertical = node.props["orientation"] as? String == "vertical"

    // A vertical slider is a horizontal one turned a quarter turn. `rotate`
    // transforms the drawing AND the pointer input, so the drag still tracks the
    // finger; it does not change the measured bounds, so the rotated control is
    // parked inside a Box that is as tall as the track is long.
    if (vertical) {
        val len = floatProp(node.props, "length") ?: 160f
        Box(
            modifier = modifier.height(len.dp).width(48.dp),
            contentAlignment = Alignment.Center,
        ) {
            MobSliderBody(node, Modifier.width(len.dp).rotate(-90f))
        }
    } else {
        MobSliderBody(node, modifier.fillMaxWidth())
    }
}

@Composable
private fun MobSliderBody(node: MobNode, modifier: Modifier) {
    val handle   = intProp(node.props, "on_change")
    val minVal   = floatProp(node.props, "min") ?: 0f
    val maxVal   = floatProp(node.props, "max") ?: 1f
    val color    = colorProp(node.props, "color")
    // Compose snaps natively when `steps` is set, which is the only way a
    // stepped slider feels right: without it the control is continuous, the
    // screen snaps the value and writes it back, and the resync below then
    // yanks the thumb to the snap point WHILE THE FINGER IS STILL DOWN. That
    // is the jump. `steps` counts the positions BETWEEN the endpoints, so a
    // 1..5 rating is 3, and 0 means continuous.
    val steps = intProp(node.props, "steps")?.coerceAtLeast(0) ?: 0
    val colors = if (color != Color.Unspecified)
        SliderDefaults.colors(thumbColor = color, activeTrackColor = color)
    else
        SliderDefaults.colors()

    val range = floatListProp(node.props, "values")
    if (range != null) {
        MobRangeSlider(node, modifier, range, minVal, maxVal, steps, colors, handle)
        return
    }

    // The value the screen last told us, and the one under the finger.
    //
    // Accepting an incoming value DURING a drag is what made the thumb stutter:
    // every move sends a value to the BEAM, which re-renders the whole tree and
    // sends it back, and by the time that tree lands the finger has moved on —
    // so the "current" value in it is already stale and yanks the thumb
    // backwards. The next move pushes it forward again. Half a second of
    // fighting, once per frame, exactly like a controlled React input on a slow
    // round trip.
    //
    // So while `dragging` the thumb follows the finger alone. On release the
    // next render is accepted, which is when a screen that clamped, snapped or
    // rejected the value gets to move the thumb to the truth.
    val incomingVal = floatProp(node.props, "value") ?: minVal
    val epoch = LocalRenderEpoch.current
    var localVal by remember { mutableStateOf(incomingVal) }
    var seenEpoch by remember { mutableStateOf(-1) }
    var dragging by remember { mutableStateOf(false) }

    if (epoch != seenEpoch) {
        seenEpoch = epoch
        if (!dragging && incomingVal != localVal) localVal = incomingVal
    }

    Slider(
        value         = localVal,
        onValueChange = { new ->
            dragging = true
            localVal = new
            handle?.let { MobBridge.nativeSendChangeFloat(it, new) }
        },
        onValueChangeFinished = { dragging = false },
        valueRange    = minVal..maxVal,
        steps         = steps,
        modifier      = modifier,
        colors        = colors,
    )
}

// Two thumbs, hand-built.
//
// Compose's RangeSlider cannot do push collision: it clamps the dragged thumb at
// the stationary one and then reports the CLAMPED value, so once they meet
// nothing says the finger is still pushing. This control owns its drag, so it
// always knows the pointer — which is the signal push needs, and is how the
// headless does it.
//
// The pair comes back as one `"lo,hi"` string; the change channel carries a
// single value otherwise.
@Composable
private fun MobRangeSlider(
    node: MobNode,
    modifier: Modifier,
    range: List<Float>,
    minVal: Float,
    maxVal: Float,
    steps: Int,
    colors: androidx.compose.material3.SliderColors,
    handle: Int?,
) {
    val gap = floatProp(node.props, "min_gap") ?: 0f
    val stop = (node.props["collision"] as? String) == "stop"
    val span = (maxVal - minVal).takeIf { it > 0f } ?: 1f
    val stepSize = if (steps > 0) span / (steps + 1) else 0f

    val incoming = range[0] to range[1]
    val epoch = LocalRenderEpoch.current
    var local by remember { mutableStateOf(incoming) }
    var seenEpoch by remember { mutableStateOf(-1) }
    var dragging by remember { mutableStateOf(false) }
    var grabLo by remember { mutableStateOf(true) }

    if (epoch != seenEpoch) {
        seenEpoch = epoch
        if (!dragging && incoming != local) local = incoming
    }

    fun snap(v: Float): Float {
        val clamped = v.coerceIn(minVal, maxVal)
        if (stepSize <= 0f) return clamped
        return (minVal + Math.round((clamped - minVal) / stepSize) * stepSize)
            .coerceIn(minVal, maxVal)
    }

    // Apply the gap using the FINGER's target, not a clamped one — the whole
    // point of owning the drag.
    fun place(target: Float): Pair<Float, Float> {
        val (lo, hi) = local
        return if (grabLo) {
            val newLo = snap(target)
            if (hi - newLo >= gap) newLo to hi
            else if (stop) minOf(newLo, hi - gap).coerceAtLeast(minVal) to hi
            else {
                val pushedHi = (newLo + gap).coerceAtMost(maxVal)
                (pushedHi - gap) to pushedHi
            }
        } else {
            val newHi = snap(target)
            if (newHi - lo >= gap) lo to newHi
            else if (stop) lo to maxOf(newHi, lo + gap).coerceAtMost(maxVal)
            else {
                val pushedLo = (newHi - gap).coerceAtLeast(minVal)
                pushedLo to (pushedLo + gap)
            }
        }
    }

    val track = colors.disabledInactiveTrackColor
    val accent = colors.thumbColor

    Canvas(
        modifier = modifier
            .height(44.dp)
            .pointerInput(gap, stop, minVal, maxVal, steps) {
                fun toValue(x: Float) = minVal + (x / size.width.toFloat()) * span
                detectDragGestures(
                    onDragStart = { off ->
                        val v = toValue(off.x)
                        grabLo = kotlin.math.abs(v - local.first) <= kotlin.math.abs(v - local.second)
                        dragging = true
                        local = place(v)
                        handle?.let {
                            MobBridge.nativeSendChangeStr(it, "${local.first},${local.second}")
                        }
                    },
                    onDrag = { change, _ ->
                        local = place(toValue(change.position.x))
                        handle?.let {
                            MobBridge.nativeSendChangeStr(it, "${local.first},${local.second}")
                        }
                    },
                    onDragEnd = { dragging = false },
                    onDragCancel = { dragging = false },
                )
            }
    ) {
        val y = size.height / 2f
        val loX = ((local.first - minVal) / span) * size.width
        val hiX = ((local.second - minVal) / span) * size.width
        drawLine(track, Offset(0f, y), Offset(size.width, y), strokeWidth = 10f, cap = StrokeCap.Round)
        drawLine(accent, Offset(loX, y), Offset(hiX, y), strokeWidth = 10f, cap = StrokeCap.Round)
        drawCircle(accent, radius = 22f, center = Offset(loX, y))
        drawCircle(accent, radius = 22f, center = Offset(hiX, y))
    }
}

private fun floatListProp(props: Map<String, Any?>, key: String): List<Float>? {
    val raw = when (val v = props[key]) {
        is List<*> -> v.mapNotNull { (it as? Number)?.toFloat() }
        is JSONArray -> (0 until v.length()).mapNotNull { (v.get(it) as? Number)?.toFloat() }
        else -> null
    }
    return raw?.takeIf { it.size >= 2 }?.let { listOf(it[0], it[1]) }
}

@Composable
private fun MobDivider(node: MobNode, modifier: Modifier) {
    val thickness = floatProp(node.props, "thickness") ?: 1f
    val color     = colorProp(node.props, "color")
    HorizontalDivider(
        modifier  = modifier,
        thickness = thickness.dp,
        color     = if (color != Color.Unspecified) color else DividerDefaults.color,
    )
}

@Composable
private fun MobSpacer(node: MobNode, modifier: Modifier) {
    val size = floatProp(node.props, "size")
    // size() sets both width and height so Spacer works as a gap in both Column and Row.
    Spacer(modifier = if (size != null) modifier.size(size.dp) else modifier)
}

@Composable
private fun MobProgress(node: MobNode, modifier: Modifier) {
    val value = floatProp(node.props, "value")
    val color = colorProp(node.props, "color")
    val trackColor = if (color != Color.Unspecified) color else Color.Unspecified

    if (value != null) {
        LinearProgressIndicator(
            progress    = { value },
            modifier    = modifier.fillMaxWidth(),
            color       = if (trackColor != Color.Unspecified) trackColor else Color.Unspecified,
        )
    } else {
        LinearProgressIndicator(
            modifier = modifier.fillMaxWidth(),
            color    = if (trackColor != Color.Unspecified) trackColor else Color.Unspecified,
        )
    }
}

@Composable
private fun MobImage(node: MobNode, modifier: Modifier) {
    val src          = node.props["src"] as? String
    val contentScale = when (node.props["content_mode"] as? String) {
        "fill"    -> ContentScale.Crop
        "stretch" -> ContentScale.FillBounds
        else      -> ContentScale.Fit
    }
    val cornerRadius = floatProp(node.props, "corner_radius") ?: 0f
    val fixedWidth   = floatProp(node.props, "width")
    val fixedHeight  = floatProp(node.props, "height")

    // Coil's AsyncImage expects a URL string for remote images or a File object for
    // local paths. Passing a bare path string as a model causes it to treat it as a
    // relative URL and fail silently. Detect local paths and wrap in File.
    val model: Any? = when {
        src == null -> null
        src.startsWith("http://") || src.startsWith("https://") -> src
        else -> java.io.File(src)
    }

    var m = modifier
    if (fixedWidth  != null) m = m.width(fixedWidth.dp)
    if (fixedHeight != null) m = m.height(fixedHeight.dp)
    if (cornerRadius > 0f)   m = m.clip(RoundedCornerShape(cornerRadius.dp))

    AsyncImage(
        model              = model,
        contentDescription = null,
        contentScale       = contentScale,
        modifier           = m,
    )
}

@Composable
private fun MobIcon(node: MobNode, modifier: Modifier) {
    val name        = node.props["name"] as? String ?: "questionmark"
    val tint        = colorProp(node.props, "text_color")
    val fontSizeSp  = sizeProp(node.props, "text_size")
    val sizeDp      = if (fontSizeSp != androidx.compose.ui.unit.TextUnit.Unspecified)
        fontSizeSp.value.dp else 24.dp
    val description = node.props["text"] as? String

    val onTap   = (node.props["on_tap"] as? Number)?.toInt()
    val baseMod = if (onTap != null) modifier.clickable { MobBridge.nativeSendTap(onTap) } else modifier

    Icon(
        imageVector       = materialIconFor(name),
        contentDescription = description,
        tint              = if (tint == Color.Unspecified) Color.Unspecified else tint,
        modifier          = baseMod.size(sizeDp),
    )
}

// Logical icon name → Material icon. Names mirror MobRootView.swift's
// sfSymbolName/1 so the same `name:` prop renders an Apple-styled icon on iOS
// and a Material-styled icon on Android. Unknown names fall back to a "?".
private fun materialIconFor(logical: String): androidx.compose.ui.graphics.vector.ImageVector =
    when (logical) {
        "settings"        -> Icons.Filled.Settings
        "back"            -> Icons.Filled.ArrowBack
        "forward"         -> Icons.Filled.ArrowForward
        "close"           -> Icons.Filled.Close
        "add"             -> Icons.Filled.Add
        "remove"          -> Icons.Filled.Remove
        "edit"            -> Icons.Filled.Edit
        "check"           -> Icons.Filled.Check
        "chevron_right"   -> Icons.Filled.ChevronRight
        "chevron_left"    -> Icons.Filled.ChevronLeft
        "chevron_up"      -> Icons.Filled.KeyboardArrowUp
        "chevron_down"    -> Icons.Filled.ExpandMore
        "info"            -> Icons.Filled.Info
        "warning"         -> Icons.Filled.Warning
        "error"           -> Icons.Filled.Error
        "search"          -> Icons.Filled.Search
        "trash"           -> Icons.Filled.Delete
        "share"           -> Icons.Filled.Share
        "more"            -> Icons.Filled.MoreVert
        "menu"            -> Icons.Filled.Menu
        "refresh"         -> Icons.Filled.Refresh
        "favorite"        -> Icons.Filled.FavoriteBorder
        "favorite_filled" -> Icons.Filled.Favorite
        "star"            -> Icons.Filled.StarBorder
        "star_filled"     -> Icons.Filled.Star
        "user"            -> Icons.Filled.Person
        "home"            -> Icons.Filled.Home
        "expand_more"     -> Icons.Filled.ExpandMore
        "expand_less"     -> Icons.Filled.ExpandLess
        else              -> Icons.Filled.QuestionMark
    }

@Composable
private fun MobCameraPreview(node: MobNode, modifier: Modifier) {
    val facingStr  = (node.props["facing"] as? String) ?: "back"
    val cameraSelector = if (facingStr == "front")
        CameraSelector.DEFAULT_FRONT_CAMERA
    else
        CameraSelector.DEFAULT_BACK_CAMERA
    val context        = LocalContext.current
    val lifecycleOwner = context as LifecycleOwner

    // PreviewView is held in remember so the LaunchedEffect can rebind to
    // the same surface provider across recompositions. COMPATIBLE mode
    // uses TextureView so the preview renders inside the normal Compose
    // Z-order — PERFORMANCE (default) uses SurfaceView which punches
    // through above Compose and hides any overlay drawn on top of the
    // camera (e.g. bounding boxes, status text). FILL_CENTER center-crops
    // the camera image to fill the view.
    val previewView = remember(context) {
        PreviewView(context).apply {
            scaleType = PreviewView.ScaleType.FILL_CENTER
            implementationMode = PreviewView.ImplementationMode.COMPATIBLE
        }
    }

    // Bind in a LaunchedEffect keyed only on cameraSelector — NOT in
    // AndroidView's update block. The update block re-runs on every
    // recomposition, so wiring the bind there caused continual
    // unbindAll/bind cycles whenever any sibling state ticked (e.g. an
    // FPS counter), making the TextureView surface flicker and fight
    // with overlays.
    LaunchedEffect(cameraSelector) {
        val providerFuture = ProcessCameraProvider.getInstance(context)
        providerFuture.addListener({
            val provider = providerFuture.get()
            MobBridge.previewCameraProvider = provider
            val preview = CameraPreview.Builder().build().also {
                it.setSurfaceProvider(previewView.surfaceProvider)
            }
            val useCases = mutableListOf<UseCase>(preview)
            try {
                provider.unbindAll()
                provider.bindToLifecycle(lifecycleOwner, cameraSelector, *useCases.toTypedArray())
            } catch (e: Exception) {
                Log.e("MobCamera", "bindToLifecycle failed: ${e.message}")
            }
        }, context.mainExecutor)
    }

    // clipToBounds keeps the TextureView's surface texture from bleeding
    // past the AndroidView's declared layout bounds; without it, sibling
    // Compose nodes adjacent to the preview can be overdrawn by the
    // camera surface.
    AndroidView(modifier = modifier.clipToBounds(), factory = { previewView })
}

private val MOB_JS_SHIM = """
(function(){
  if(window.mob)return;
  var _h=[];
  window.mob={
    send:function(d){MobNative.postMessage(JSON.stringify(d));},
    onMessage:function(h){_h.push(h);return function(){_h=_h.filter(function(x){return x!==h;});};},
    _dispatch:function(j){try{var d=JSON.parse(j);_h.forEach(function(h){h(d);});}catch(e){}}
  };
})();
""".trimIndent()

@Composable
private fun MobWebView(node: MobNode, modifier: Modifier) {
    val url       = node.props["url"] as? String ?: return
    val allowStr  = node.props["allow"] as? String ?: ""
    val allowList = allowStr.split(",").filter { it.isNotEmpty() }
    val title     = node.props["title"] as? String

    // File-chooser plumbing for HTML <input type="file"> inside the WebView
    // (e.g. Livebook's Upload import, attachments). Without a WebChromeClient
    // that handles onShowFileChooser, tapping a file input does nothing.
    val filePathCallback =
        remember { mutableStateOf<android.webkit.ValueCallback<Array<android.net.Uri>>?>(null) }
    val fileChooserLauncher =
        androidx.activity.compose.rememberLauncherForActivityResult(
            androidx.activity.result.contract.ActivityResultContracts.StartActivityForResult()
        ) { result ->
            val uris =
                android.webkit.WebChromeClient.FileChooserParams.parseResult(
                    result.resultCode,
                    result.data,
                )
            filePathCallback.value?.onReceiveValue(uris)
            filePathCallback.value = null
        }

    Column(modifier = modifier) {
        if (title != null) {
            Text(text = title, fontSize = 12.sp,
                 modifier = Modifier.padding(horizontal = 12.dp, vertical = 4.dp))
        }
        AndroidView(
            modifier = Modifier.weight(1f),
            factory  = { ctx ->
                android.webkit.WebView(ctx).apply {
                    // Fill the AndroidView's allocated bounds. Without explicit
                    // MATCH_PARENT layout params the WebView defaults to
                    // wrap_content, so a full-viewport web app (CSS 100vh/100%,
                    // e.g. an xterm.js terminal) measures its container as 0px
                    // and collapses to nothing. useWideViewPort +
                    // loadWithOverviewMode make the WebView honour the page's
                    // viewport meta so vh units resolve correctly.
                    layoutParams = android.view.ViewGroup.LayoutParams(
                        android.view.ViewGroup.LayoutParams.MATCH_PARENT,
                        android.view.ViewGroup.LayoutParams.MATCH_PARENT,
                    )
                    settings.javaScriptEnabled = true
                    settings.domStorageEnabled = true
                    settings.useWideViewPort = true
                    settings.loadWithOverviewMode = true
                    addJavascriptInterface(object : Any() {
                        @android.webkit.JavascriptInterface
                        fun postMessage(json: String) {
                            MobBridge.nativeDeliverWebViewMessage(0L, json)
                        }
                    }, "MobNative")
                    webViewClient = object : android.webkit.WebViewClient() {
                        override fun onPageFinished(view: android.webkit.WebView, pageUrl: String) {
                            view.evaluateJavascript(MOB_JS_SHIM, null)
                        }
                        override fun shouldOverrideUrlLoading(
                            view: android.webkit.WebView,
                            request: android.webkit.WebResourceRequest
                        ): Boolean {
                            if (allowList.isEmpty()) return false
                            val reqUrl = request.url.toString()
                            if (allowList.any { reqUrl.startsWith(it) }) return false
                            MobBridge.nativeDeliverWebViewBlocked(0L, reqUrl)
                            return true
                        }
                    }
                    webChromeClient = object : android.webkit.WebChromeClient() {
                        override fun onShowFileChooser(
                            webView: android.webkit.WebView?,
                            callback: android.webkit.ValueCallback<Array<android.net.Uri>>?,
                            params: android.webkit.WebChromeClient.FileChooserParams?,
                        ): Boolean {
                            // Cancel any in-flight chooser, then launch the picker the
                            // page asked for (params carries its accept/multiple flags).
                            filePathCallback.value?.onReceiveValue(null)
                            filePathCallback.value = callback
                            val intent = params?.createIntent()
                            return if (intent != null) {
                                try {
                                    fileChooserLauncher.launch(intent)
                                    true
                                } catch (e: Exception) {
                                    filePathCallback.value = null
                                    false
                                }
                            } else {
                                filePathCallback.value = null
                                false
                            }
                        }
                    }
                    MobBridge.webView = this
                    loadUrl(url)
                }
            },
            update = { wv -> MobBridge.webView = wv }
        )
    }
}

// ── Canvas (Mob.Canvas declarative draw spec) ───────────────────────────────
// Renders the node.props["draw"] list via Compose Canvas. Each op is a
// Map<String, Any?> with an "op" key plus op-specific fields, pre-resolved
// by the Elixir renderer (color tokens already converted to ARGB integers).
// A drawn control can only be the control if the touch carries a position.
// Mob's tap path (Modifier.clickable) reports none, which is why the hue strip,
// alpha strip and angle dial each had to park a native <Slider> underneath to do
// the actual driving.
//
// on_drag closes that using the event the framework already defines —
// mob_send_drag -> {:drag, tag, %{x:, y:, dx:, dy:, phase:}} — which iOS has
// emitted from MobCanvasView since 0.7. This is the Android half, matched to it
// sample for sample.
//
// Deliberately not Modifier.draggable: draggable waits for touch slop, so a
// plain tap on the strip would never move anything, and tapping the colour you
// want is the whole point. awaitFirstDown fires on touch-down, which is also
// what iOS's DragGesture(minimumDistance: 0) does.
@Composable
private fun canvasDragModifier(node: MobNode, declaredW: Float, declaredH: Float): Modifier {
    val handle = intProp(node.props, "on_drag") ?: return Modifier

    // Deliberately NOT keyed on the handle (as mob_new's own bridge does since
    // Mob 0.7.38). A handle carries its render generation, every drag sample
    // re-renders the screen, and every render registers fresh handle ints, so a
    // gesture keyed on the handle was cancelled one sample in: `began` and one
    // `dragging` arrived, `ended` never did, and a splitter or a window moved a
    // few pixels and stopped. Keep one gesture alive and send each sample
    // through the handle of the latest render, which is the only one native
    // still accepts.
    val liveHandle by rememberUpdatedState(handle)
    val liveW by rememberUpdatedState(declaredW)
    val liveH by rememberUpdatedState(declaredH)

    return Modifier.pointerInput(Unit) {
        awaitEachGesture {
            // requireUnconsumed = false: an enclosing <Scroll> has already seen
            // this down, and that must not stop the strip responding to it.
            val down = awaitFirstDown(requireUnconsumed = false)

            val wPx = size.width.toFloat()
            val hPx = size.height.toFloat()
            if (wPx <= 0f || hPx <= 0f) return@awaitEachGesture

            // px -> canvas logical units. MobCanvas scales its ops by
            // measured/declared, so dividing the touch by the SAME ratio puts the
            // finger in exactly the space the ops were authored in. Comparing a
            // pixel position against the dp `width` prop is the thing that must
            // never happen here.
            val ux = if (liveW > 0f) liveW / wPx else 1f
            val uy = if (liveH > 0f) liveH / hPx else 1f

            var last = down.position
            MobBridge.nativeSendDrag(liveHandle, down.position.x * ux, down.position.y * uy, 0f, 0f, "began")
            down.consume()

            var dragging = true
            while (dragging) {
                val event = awaitPointerEvent()
                val change = event.changes.firstOrNull { it.id == down.id } ?: break

                if (change.pressed) {
                    val d = change.position - last
                    last = change.position
                    MobBridge.nativeSendDrag(
                        liveHandle, change.position.x * ux, change.position.y * uy,
                        d.x * ux, d.y * uy, "dragging"
                    )
                    change.consume()
                } else {
                    MobBridge.nativeSendDrag(
                        liveHandle, change.position.x * ux, change.position.y * uy, 0f, 0f, "ended"
                    )
                    change.consume()
                    dragging = false
                }
            }
        }
    }
}

@Composable
private fun MobCanvas(node: MobNode, modifier: Modifier) {
    val width = floatProp(node.props, "width") ?: 0f
    val height = floatProp(node.props, "height") ?: 0f
    @Suppress("UNCHECKED_CAST")
    val ops: List<Map<String, Any?>> = when (val raw = node.props["draw"]) {
        is JSONArray -> (0 until raw.length()).map { i -> jsonObjectToMap(raw.getJSONObject(i)) }
        is List<*>   -> raw as List<Map<String, Any?>>
        else         -> emptyList()
    }

    val sized = if (width > 0f && height > 0f) {
        modifier.size(width.dp, height.dp)
    } else {
        modifier
    }.then(canvasDragModifier(node, width, height))

    Canvas(modifier = sized) {
        // Mob.Canvas coordinates are canvas-LOCAL logical units: an op at
        // (width / 2, height / 2) must land dead centre whatever the canvas
        // actually measures. canvasFloat treats a unit as one dp, which is
        // exact while the canvas gets the dp size it asked for — but a parent
        // constraint (or an omitted width/height) can hand us a different box,
        // and then every op silently draws to the wrong place. Scaling by the
        // measured/declared ratio restores the contract in that case and is a
        // no-op in the common one.
        val declaredW = width.dp.toPx()
        val declaredH = height.dp.toPx()
        val sx = if (declaredW > 0f) size.width / declaredW else 1f
        val sy = if (declaredH > 0f) size.height / declaredH else 1f

        if (sx == 1f && sy == 1f) {
            ops.forEach { op -> drawCanvasOp(op) }
        } else {
            // Pivot at the origin: Mob canvases are top-left based, not centred.
            scale(sx, sy, pivot = Offset.Zero) {
                ops.forEach { op -> drawCanvasOp(op) }
            }
        }
    }
}

private fun DrawScope.drawCanvasOp(op: Map<String, Any?>) {
    val opName = op["op"] as? String ?: return
    val color = canvasColor(op["color"])
    val opacity = (op["opacity"] as? Double)?.toFloat() ?: 1f
    val isFill = (op["fill"] as? Boolean) ?: false
    val stroke = canvasStroke(op)

    when (opName) {
        "line" -> drawLine(
            color = color,
            start = Offset(canvasFloat(op["x1"]), canvasFloat(op["y1"])),
            end = Offset(canvasFloat(op["x2"]), canvasFloat(op["y2"])),
            strokeWidth = stroke.width,
            cap = stroke.cap,
            pathEffect = stroke.pathEffect,
            alpha = opacity
        )

        "circle" -> {
            val center = Offset(canvasFloat(op["x"]), canvasFloat(op["y"]))
            val radius = canvasFloat(op["r"])
            if (isFill) {
                drawCircle(color = color, radius = radius, center = center, alpha = opacity)
            } else {
                drawCircle(color = color, radius = radius, center = center, alpha = opacity, style = stroke)
            }
        }

        "ellipse" -> {
            val cx = canvasFloat(op["x"])
            val cy = canvasFloat(op["y"])
            val rx = canvasFloat(op["rx"])
            val ry = canvasFloat(op["ry"])
            val topLeft = Offset(cx - rx, cy - ry)
            val size = ComposeSize(rx * 2, ry * 2)
            if (isFill) {
                drawOval(color = color, topLeft = topLeft, size = size, alpha = opacity)
            } else {
                drawOval(color = color, topLeft = topLeft, size = size, alpha = opacity, style = stroke)
            }
        }

        "arc" -> {
            // Mob.Canvas arc: degrees, 0° to the right, sweeping clockwise.
            // Compose drawArc takes startAngle + sweepAngle in degrees, same convention.
            val cx = canvasFloat(op["x"])
            val cy = canvasFloat(op["y"])
            val r = canvasFloat(op["r"])
            // Degrees are SCALARS — canvasFloat is a length converter (dp.toPx()),
            // so running an angle through it multiplied it by the display density:
            // -90 became -236 and a 45° sweep became 118°, which drew a long arc
            // from the lower-left instead of a short one from the top. The radius
            // and centre above are lengths and must keep the conversion.
            val startDeg = rawFloat(op["start_deg"])
            val endDeg = rawFloat(op["end_deg"])
            val sweep = endDeg - startDeg
            drawArc(
                color = color,
                startAngle = startDeg,
                sweepAngle = sweep,
                useCenter = false,
                topLeft = Offset(cx - r, cy - r),
                size = ComposeSize(r * 2, r * 2),
                alpha = opacity,
                style = stroke
            )
        }

        "rect" -> {
            val topLeft = Offset(canvasFloat(op["x"]), canvasFloat(op["y"]))
            val size = ComposeSize(canvasFloat(op["w"]), canvasFloat(op["h"]))
            val radius = canvasFloat(op["radius"])
            if (radius > 0f) {
                val cornerRadius = androidx.compose.ui.geometry.CornerRadius(radius, radius)
                if (isFill) {
                    drawRoundRect(color = color, topLeft = topLeft, size = size,
                        cornerRadius = cornerRadius, alpha = opacity)
                } else {
                    drawRoundRect(color = color, topLeft = topLeft, size = size,
                        cornerRadius = cornerRadius, alpha = opacity, style = stroke)
                }
            } else {
                if (isFill) {
                    drawRect(color = color, topLeft = topLeft, size = size, alpha = opacity)
                } else {
                    drawRect(color = color, topLeft = topLeft, size = size, alpha = opacity, style = stroke)
                }
            }
        }

        "path" -> {
            @Suppress("UNCHECKED_CAST")
            val pts = op["points"] as? List<List<Any?>> ?: return
            if (pts.isEmpty()) return
            val closed = (op["closed"] as? Boolean) ?: false
            val path = Path().apply {
                moveTo(canvasFloat(pts[0].getOrNull(0)), canvasFloat(pts[0].getOrNull(1)))
                for (i in 1 until pts.size) {
                    lineTo(canvasFloat(pts[i].getOrNull(0)), canvasFloat(pts[i].getOrNull(1)))
                }
                if (closed || isFill) close()
            }
            if (isFill) {
                drawPath(path = path, color = color, alpha = opacity)
            } else {
                drawPath(path = path, color = color, alpha = opacity, style = stroke)
            }
        }

        "text" -> {
            val str = op["text"] as? String ?: return
            val size = canvasFloat(op["size"])
            val anchor = op["anchor"] as? String ?: "start"
            val weight = op["weight"] as? String
            // Compose has no DrawScope text primitive prior to TextMeasurer; the
            // simplest cross-version path is the platform Canvas via drawIntoCanvas.
            // Anchor is handled by measuring with Paint and offsetting x.
            drawIntoCanvas { canvas ->
                val paint = Paint().apply {
                    isAntiAlias = true
                    textSize = size
                    this.color = color.toArgb()
                    alpha = (opacity * 255).toInt().coerceIn(0, 255)
                    typeface = canvasTypeface(weight)
                }
                val measured = paint.measureText(str)
                val x = canvasFloat(op["x"])
                val y = canvasFloat(op["y"])
                val drawX = when (anchor) {
                    "center" -> x - measured / 2f
                    "end"    -> x - measured
                    else     -> x
                }
                // Compose Canvas positions text by baseline; offset by font ascent
                // so y is the top edge (matches SwiftUI Canvas convention).
                val baseline = y - paint.fontMetrics.ascent
                canvas.nativeCanvas.drawText(str, drawX, baseline, paint)
            }
        }

        "image" -> {
            // Image asset rendering deferred — needs context-aware loading from the
            // app's drawable resources or asset catalog. Tracked separately.
        }
    }
}

// Canvas coordinates from BEAM are in dp (matching the canvas's declared
// width/height). Compose's DrawScope works in pixels, so convert dp→px here.
// A number used as a number: angles, ratios, counts. Anything that is a LENGTH
// goes through canvasFloat instead, which converts logical units to pixels.
private fun rawFloat(v: Any?): Float = when (v) {
    is Float  -> v
    is Double -> v.toFloat()
    is Int    -> v.toFloat()
    is Long   -> v.toFloat()
    else      -> 0f
}

private fun DrawScope.canvasFloat(v: Any?): Float {
    val dp = when (v) {
        is Float  -> v
        is Double -> v.toFloat()
        is Int    -> v.toFloat()
        is Long   -> v.toFloat()
        else      -> 0f
    }
    return dp.dp.toPx()
}

private fun canvasColor(v: Any?): Color = when (v) {
    is Long   -> Color(v.toInt())
    is Int    -> Color(v)
    is Double -> Color(v.toLong().toInt())
    is String -> {
        // Hex string fallback ("#rrggbb"). Pre-resolved ARGB integers are the
        // hot path; this is for raw color strings that bypass theme resolution.
        if (v.startsWith("#") && v.length == 7) {
            val rgb = v.substring(1).toLong(16)
            val r = ((rgb shr 16) and 0xFF).toInt()
            val g = ((rgb shr 8) and 0xFF).toInt()
            val b = (rgb and 0xFF).toInt()
            Color(red = r, green = g, blue = b)
        } else Color.Black
    }
    else      -> Color.Black
}

private fun DrawScope.canvasStroke(op: Map<String, Any?>): Stroke {
    val width = canvasFloat(op["width"]).let { if (it > 0f) it else 1f }
    val cap = when (op["cap"] as? String) {
        "round"  -> StrokeCap.Round
        "square" -> StrokeCap.Square
        else     -> StrokeCap.Butt
    }
    val join = when (op["join"] as? String) {
        "round" -> StrokeJoin.Round
        "bevel" -> StrokeJoin.Bevel
        else    -> StrokeJoin.Miter
    }
    @Suppress("UNCHECKED_CAST")
    val dashList = (op["dash"] as? List<Any?>)?.map { canvasFloat(it) }?.toFloatArray()
    val pathEffect = if (dashList != null && dashList.isNotEmpty()) {
        PathEffect.dashPathEffect(dashList, 0f)
    } else null
    return Stroke(width = width, cap = cap, join = join, pathEffect = pathEffect)
}

private fun canvasTypeface(weight: String?): Typeface = when (weight) {
    "bold", "semibold", "medium" -> Typeface.DEFAULT_BOLD
    else -> Typeface.DEFAULT
}

// ── GpuView ──────────────────────────────────────────────────────────────
//
// Fragment-shader-driven GPU surface backed by GLSurfaceView + GLES 3.0.
// Mirrors the iOS Mob.GpuView (MTKView + Metal) — same component API on
// the BEAM side; the shader source is GLSL ES 3.0 instead of MSL.
//
// The host owns the vertex shader (a passthrough that emits a full-screen
// quad with a varying v_uv in (0..1)). The user supplies a fragment
// shader that declares:
//
//   #version 300 es
//   precision highp float;
//   in vec2 v_uv;
//   out vec4 frag_color;
//   layout(std140) uniform Uniforms { ... };
//
// Uniforms arrive as a positional list packed by BEAM in the order the
// user wrote them. We std140-pack into a UBO at GL_BIND_BUFFER_BASE
// index 0, which the shader reads as a Uniforms block.

@Composable
private fun MobGpuView(node: MobNode, modifier: Modifier) {
    val width = floatProp(node.props, "width") ?: 0f
    val height = floatProp(node.props, "height") ?: 0f

    val shaderSrc: String = when (val raw = node.props["shader"]) {
        is String -> raw
        is JSONObject -> raw.optString("android", "")
        is Map<*, *> -> (raw["android"] as? String) ?: ""
        else -> ""
    }

    val uniformBytes: ByteArray = packGpuUniforms(node.props["uniforms"])

    val sized = if (width > 0f && height > 0f) {
        modifier.size(width.dp, height.dp)
    } else {
        modifier
    }

    // Surface the GL renderer's compile-error state to Compose so we can
    // overlay it on the failed view (parity with iOS MobGpuView). The
    // renderer runs on the GLSurfaceView's GL thread; the callback bounces
    // back to the main thread via mutableStateOf to keep Compose happy.
    val compileError = remember { mutableStateOf<String?>(null) }

    Box(modifier = sized) {
        AndroidView(
            factory = { ctx ->
                MobGpuSurfaceView(ctx) { err ->
                    ctx.mainExecutor.execute { compileError.value = err }
                }.also { v ->
                    v.applyShader(shaderSrc)
                    v.applyUniforms(uniformBytes)
                }
            },
            update = { view ->
                view.applyShader(shaderSrc)
                view.applyUniforms(uniformBytes)
            }
        )
        compileError.value?.let { err ->
            // Translucent red overlay matches the iOS MobGpuView contract:
            // a broken shader stays visible (not invisible) and the error
            // text is right on top of the offending view.
            Text(
                text = err,
                modifier = Modifier
                    .fillMaxSize()
                    .background(androidx.compose.ui.graphics.Color(0xC0FF0000))
                    .padding(8.dp),
                color = androidx.compose.ui.graphics.Color.White,
                fontSize = 12.sp
            )
        }
    }
}

private fun packGpuUniforms(raw: Any?): ByteArray {
    val list: List<Any?> = when (raw) {
        is JSONArray -> (0 until raw.length()).map { raw.get(it) }
        is List<*> -> raw
        else -> return ByteArray(0)
    }

    // std140-ish packing — matches the iOS-side Swift packer:
    //   number (Double/Long/Int) -> 4 bytes at 4-byte align
    //   JSONArray/List of 2      -> 8 bytes (float2) at 8-byte align
    //   JSONArray/List of 4      -> 16 bytes (float4) at 16-byte align
    //   float3 not supported in v1.
    //
    // The shader-side std140 Uniforms block reads members in the same
    // order. User is responsible for declaring matching positions.
    val sink = java.io.ByteArrayOutputStream()

    fun alignTo(n: Int) {
        val pad = (n - sink.size() % n) % n
        repeat(pad) { sink.write(0) }
    }

    fun writeF32(f: Float) {
        val bb = ByteBuffer.allocate(4).order(ByteOrder.nativeOrder())
        bb.putFloat(f)
        sink.write(bb.array())
    }

    fun writeI32(i: Int) {
        val bb = ByteBuffer.allocate(4).order(ByteOrder.nativeOrder())
        bb.putInt(i)
        sink.write(bb.array())
    }

    for (v in list) {
        when (v) {
            is Long -> {
                alignTo(4)
                writeI32(v.toInt())
            }
            is Int -> {
                alignTo(4)
                writeI32(v)
            }
            is Number -> {
                alignTo(4)
                writeF32(v.toFloat())
            }
            is JSONArray -> {
                val n = v.length()
                if (n == 2) {
                    alignTo(8)
                    writeF32(v.getDouble(0).toFloat())
                    writeF32(v.getDouble(1).toFloat())
                } else if (n == 4) {
                    alignTo(16)
                    for (i in 0 until 4) writeF32(v.getDouble(i).toFloat())
                }
            }
            is List<*> -> {
                val n = v.size
                if (n == 2) {
                    alignTo(8)
                    for (i in 0 until 2) writeF32((v[i] as Number).toFloat())
                } else if (n == 4) {
                    alignTo(16)
                    for (i in 0 until 4) writeF32((v[i] as Number).toFloat())
                }
            }
        }
    }
    return sink.toByteArray()
}

private class MobGpuSurfaceView(
    context: android.content.Context,
    onCompileError: (String?) -> Unit = {}
) : GLSurfaceView(context) {
    private val renderer = MobGpuRenderer(onCompileError)

    init {
        setEGLContextClientVersion(3)
        setRenderer(renderer)
        renderMode = RENDERMODE_CONTINUOUSLY
    }

    fun applyShader(source: String) {
        queueEvent { renderer.recompile(source) }
        requestRender()
    }

    fun applyUniforms(bytes: ByteArray) {
        queueEvent { renderer.uniformBytes = bytes }
        requestRender()
    }
}

private class MobGpuRenderer(private val onCompileError: (String?) -> Unit) :
    GLSurfaceView.Renderer {
    @Volatile
    var uniformBytes: ByteArray = ByteArray(0)

    private var program = 0
    private var ubo = 0
    private var vbo = 0
    private var vao = 0
    private var pendingSource: String? = null
    private var currentHash: Int = 0
    private var compileError: String? = null
    private var viewportW = 1
    private var viewportH = 1

    private fun setCompileError(err: String?) {
        if (err == compileError) return
        compileError = err
        onCompileError(err)
    }

    private val passthroughVertex = """
        #version 300 es
        in vec2 a_pos;
        out vec2 v_uv;
        void main() {
            gl_Position = vec4(a_pos, 0.0, 1.0);
            v_uv = a_pos * 0.5 + 0.5;
        }
    """.trimIndent()

    override fun onSurfaceCreated(gl: GL10?, config: EGLConfig?) {
        // Full-screen quad as a triangle strip in NDC.
        val verts = floatArrayOf(
            -1f, -1f,
             1f, -1f,
            -1f,  1f,
             1f,  1f
        )
        val bb = ByteBuffer.allocateDirect(verts.size * 4).order(ByteOrder.nativeOrder())
        val fb = bb.asFloatBuffer()
        fb.put(verts).position(0)

        val vbos = IntArray(1); GLES30.glGenBuffers(1, vbos, 0); vbo = vbos[0]
        GLES30.glBindBuffer(GLES30.GL_ARRAY_BUFFER, vbo)
        GLES30.glBufferData(GLES30.GL_ARRAY_BUFFER, verts.size * 4, fb, GLES30.GL_STATIC_DRAW)

        val vaos = IntArray(1); GLES30.glGenVertexArrays(1, vaos, 0); vao = vaos[0]
        GLES30.glBindVertexArray(vao)
        GLES30.glBindBuffer(GLES30.GL_ARRAY_BUFFER, vbo)
        GLES30.glEnableVertexAttribArray(0)
        GLES30.glVertexAttribPointer(0, 2, GLES30.GL_FLOAT, false, 0, 0)

        val ubos = IntArray(1); GLES30.glGenBuffers(1, ubos, 0); ubo = ubos[0]
    }

    override fun onSurfaceChanged(gl: GL10?, width: Int, height: Int) {
        viewportW = width; viewportH = height
        GLES30.glViewport(0, 0, width, height)
    }

    override fun onDrawFrame(gl: GL10?) {
        pendingSource?.let {
            compileNow(it)
            pendingSource = null
        }

        GLES30.glClearColor(0f, 0f, 0f, 1f)
        GLES30.glClear(GLES30.GL_COLOR_BUFFER_BIT)

        if (program == 0) return

        GLES30.glUseProgram(program)

        // Upload uniforms as UBO contents bound at binding point 0.
        if (uniformBytes.isNotEmpty()) {
            GLES30.glBindBuffer(GLES30.GL_UNIFORM_BUFFER, ubo)
            val bb = ByteBuffer.wrap(uniformBytes)
            GLES30.glBufferData(GLES30.GL_UNIFORM_BUFFER, uniformBytes.size, bb, GLES30.GL_DYNAMIC_DRAW)
            GLES30.glBindBufferBase(GLES30.GL_UNIFORM_BUFFER, 0, ubo)
        }

        GLES30.glBindVertexArray(vao)
        GLES30.glDrawArrays(GLES30.GL_TRIANGLE_STRIP, 0, 4)
    }

    fun recompile(source: String) {
        val hash = source.hashCode()
        if (hash == currentHash && program != 0) return
        currentHash = hash
        pendingSource = source
    }

    private fun compileNow(source: String) {
        val vs = compileShader(GLES30.GL_VERTEX_SHADER, passthroughVertex) ?: return
        val fs = compileShader(GLES30.GL_FRAGMENT_SHADER, source) ?: run {
            GLES30.glDeleteShader(vs)
            return
        }

        val prog = GLES30.glCreateProgram()
        GLES30.glAttachShader(prog, vs)
        GLES30.glAttachShader(prog, fs)
        GLES30.glBindAttribLocation(prog, 0, "a_pos")
        GLES30.glLinkProgram(prog)
        val status = IntArray(1)
        GLES30.glGetProgramiv(prog, GLES30.GL_LINK_STATUS, status, 0)
        if (status[0] == 0) {
            setCompileError("link: " + GLES30.glGetProgramInfoLog(prog))
            GLES30.glDeleteProgram(prog)
            GLES30.glDeleteShader(vs); GLES30.glDeleteShader(fs)
            program = 0
            return
        }

        // Bind the shader's `Uniforms` block to binding point 0.
        val blockIdx = GLES30.glGetUniformBlockIndex(prog, "Uniforms")
        if (blockIdx != GLES30.GL_INVALID_INDEX) {
            GLES30.glUniformBlockBinding(prog, blockIdx, 0)
        }

        if (program != 0) GLES30.glDeleteProgram(program)
        program = prog
        setCompileError(null)
        GLES30.glDeleteShader(vs); GLES30.glDeleteShader(fs)
    }

    private fun compileShader(type: Int, source: String): Int? {
        val s = GLES30.glCreateShader(type)
        GLES30.glShaderSource(s, source)
        GLES30.glCompileShader(s)
        val status = IntArray(1)
        GLES30.glGetShaderiv(s, GLES30.GL_COMPILE_STATUS, status, 0)
        if (status[0] == 0) {
            setCompileError(GLES30.glGetShaderInfoLog(s))
            GLES30.glDeleteShader(s)
            return null
        }
        return s
    }
}

@Composable
private fun MobVideoPlayer(node: MobNode, modifier: Modifier) {
    val src = node.props["src"] as? String ?: return
    val autoplay = boolProp(node.props, "autoplay") ?: false
    val context = LocalContext.current
    // ExoPlayer / Media3 video player.
    // Requires: implementation 'androidx.media3:media3-exoplayer:1.3.0'
    //           implementation 'androidx.media3:media3-ui:1.3.0'
    // Stubbed until Media3 dependency is added to build.gradle.
    // Replace this Box with the full player implementation when the dep is present:
    androidx.compose.foundation.layout.Box(
        modifier = modifier
            .background(Color.Black),
        contentAlignment = androidx.compose.ui.Alignment.Center
    ) {
        Text("Video: $src", color = Color.White, fontSize = 12.sp)
    }
}

@Composable
private fun MobLazyList(node: MobNode, modifier: Modifier) {
    val handle    = intProp(node.props, "on_end_reached")
    val listId    = node.props["id"] as? String
    // Use a persistent LazyListState keyed by handle so scroll position survives
    // BEAM re-renders. rememberLazyListState() would reset to 0 on every data
    // update because AnimatedContent creates a fresh composition for each new
    // RootState, even when only list items changed (no navigation).
    //
    // A named list (`:id`) is keyed by that name instead, in a map navigation
    // does NOT clear.
    val listState = remember(listId, handle) {
        when {
            listId != null -> MobBridge.getOrCreateNamedListState(listId)
            handle != null -> MobBridge.getOrCreateLazyListState(handle)
            else -> LazyListState()
        }
    }

    // Register by :id so Mob.Test.scroll_info/scroll_to can address this list.
    (node.props["id"] as? String)?.let { id ->
        MobBridge.scrollHandle(id).lazyState = listState
    }

    val reachedEnd by remember {
        derivedStateOf {
            val lastVisible = listState.layoutInfo.visibleItemsInfo.lastOrNull()?.index ?: -1
            val total       = listState.layoutInfo.totalItemsCount
            total > 0 && lastVisible >= total - 1
        }
    }

    LaunchedEffect(reachedEnd) {
        if (reachedEnd) handle?.let { MobBridge.nativeSendTap(it) }
    }

    LazyColumn(state = listState, modifier = modifier.fillMaxWidth()) {
        items(node.children) { child -> RenderNode(child) }
    }
}

@Composable
private fun MobTabBar(node: MobNode, modifier: Modifier) {
    val tabs     = tabDefsProp(node.props)
    val activeId = (node.props["active"] as? String) ?: tabs.firstOrNull()?.get("id") ?: ""
    val handle   = intProp(node.props, "on_tab_select")
    val activeIdx = tabs.indexOfFirst { it["id"] == activeId }.coerceAtLeast(0)

    Scaffold(
        modifier  = modifier,
        bottomBar = {
            NavigationBar {
                tabs.forEachIndexed { index, tab ->
                    NavigationBarItem(
                        selected = index == activeIdx,
                        onClick  = { handle?.let { MobBridge.nativeSendChangeStr(it, tab["id"] ?: "") } },
                        label    = { Text(tab["label"] ?: "") },
                        icon     = { Icon(materialIconForLogical(tab["icon"] ?: ""), contentDescription = tab["label"]) }
                    )
                }
            }
        }
    ) { innerPadding ->
        if (activeIdx < node.children.size) {
            RenderNode(node.children[activeIdx], Modifier.padding(innerPadding))
        }
    }
}

// ── Modifier helpers ──────────────────────────────────────────────────────────

// The open side of a fraction clip: far enough out that whatever the node draws
// past its bounds there stays visible, finite so it survives the canvas
// transforms (Float.MAX_VALUE times a layer scale is infinity).
private const val MOB_CLIP_UNBOUNDED = 1_000_000f

// clip_width / clip_height: the fraction f (0..1) of the node's own laid-out
// width / height that stays visible. Each cuts at one line only: clip_width at
// leading edge + f * width (leading = left in LTR, right in RTL), keeping
// everything on the leading side of it, including what the node draws past its
// leading bound; clip_height at top + f * height, keeping everything above it.
// An axis with no prop is open on both sides. Both set: the intersection.
// Absent or >= 1 adds nothing to the chain; <= 0 draws nothing.
//
// A clipRect around drawContent, not a layout change: the node still measures
// and places at full size, so its parent and siblings are unaffected, and only
// its drawing is cut (Android's RatingBar ClipDrawable does the same). It must
// be first in nodeModifier so the content it wraps includes the background,
// border and children. Draw-only, so hit testing is unchanged. layoutDirection
// is the DrawScope's, which Compose takes from LocalLayoutDirection for the
// node; nodeModifier is not composable and cannot read the local itself.
private fun mobFractionClip(props: Map<String, Any?>): Modifier {
    val keepWidth = floatProp(props, "clip_width")?.coerceIn(0f, 1f) ?: 1f
    val keepHeight = floatProp(props, "clip_height")?.coerceIn(0f, 1f) ?: 1f
    if (keepWidth >= 1f && keepHeight >= 1f) return Modifier
    return Modifier.drawWithContent {
        if (keepWidth <= 0f || keepHeight <= 0f) return@drawWithContent
        var left = -MOB_CLIP_UNBOUNDED
        var right = MOB_CLIP_UNBOUNDED
        if (keepWidth < 1f) {
            val visibleWidth = size.width * keepWidth
            if (layoutDirection == LayoutDirection.Rtl) {
                left = size.width - visibleWidth
            } else {
                right = visibleWidth
            }
        }
        val bottom = if (keepHeight < 1f) size.height * keepHeight else MOB_CLIP_UNBOUNDED
        clipRect(left = left, top = -MOB_CLIP_UNBOUNDED, right = right, bottom = bottom) {
            this@drawWithContent.drawContent()
        }
    }
}

private fun nodeModifier(props: Map<String, Any?>): Modifier {
    var m: Modifier = mobFractionClip(props)
    val cornerRadius = floatProp(props, "corner_radius") ?: 0f
    val shape = if (cornerRadius > 0f) RoundedCornerShape(cornerRadius.dp) else null

    // Background must come before padding so it fills the full area (including
    // padding space). If background were applied after padding, it would only
    // draw behind the inner content area — making empty boxes invisible.
    // When a corner radius is present, clip the background to that shape so
    // rectangular bleed doesn't show through the rounded corners.
    longColorProp(props, "background")?.let { bg ->
        m = if (shape != null) m.background(bg, shape) else m.background(bg)
    }

    // Border (opt-in: requires both border_color and border_width). Drawn on
    // the same shape as the background so rounded boxes get a proper outline.
    val borderColor = longColorProp(props, "border_color")
    val borderWidth = floatProp(props, "border_width") ?: 0f
    if (borderColor != null && borderWidth > 0f) {
        m = if (shape != null) m.border(borderWidth.dp, borderColor, shape)
            else m.border(borderWidth.dp, borderColor)
    }

    val uniform = intProp(props, "padding")
    val top     = intProp(props, "padding_top")
    val right   = intProp(props, "padding_right")
    val bottom  = intProp(props, "padding_bottom")
    val left    = intProp(props, "padding_left")
    val hasEdge = top != null || right != null || bottom != null || left != null
    m = when {
        hasEdge  -> m.padding(
            top    = (top    ?: uniform ?: 0).dp,
            end    = (right  ?: uniform ?: 0).dp,
            bottom = (bottom ?: uniform ?: 0).dp,
            start  = (left   ?: uniform ?: 0).dp,
        )
        uniform != null -> m.padding(uniform.dp)
        else            -> m
    }

    // Clip children to shape after padding so the rounded mask covers the
    // entire padded area, not just the inner content.
    if (shape != null) m = m.clip(shape)

    if (boolProp(props, "fill_width") == true) m = m.fillMaxWidth()
    // fill_height: true stretches the node to the parent's vertical bounds.
    // Used by full-screen overlay boxes whose center alignment needs the
    // viewport as its reference frame, not the contained children's height.
    if (boolProp(props, "fill_height") == true) m = m.fillMaxHeight()

    // Explicit width / height — when set, the node uses that exact size
    // instead of stretching to fill its parent. Used by SquareTriangle's
    // ring cells (110x110 boxes acting as rings via corner_radius +
    // border).
    floatProp(props, "width")?.let  { w -> m = m.width(w.dp) }
    floatProp(props, "height")?.let { h -> m = m.height(h.dp) }

    // aspect_ratio: lock a node to width:height = ratio. Common use is
    // <Box fill_width={true} aspect_ratio={1.0}> to make a square area
    // (e.g. camera preview + overlay canvas that need to match the
    // model's center-cropped square frame so coords align).
    floatProp(props, "aspect_ratio")?.let { r -> if (r > 0f) m = m.aspectRatio(r) }

    // Per-node offset is NOT applied here. Compose's Modifier.offset on the
    // node's own modifier chain didn't displace siblings reliably when stacking
    // multiple offset boxes inside a parent Box. RenderNode wraps the whole
    // node in an outer Box(Modifier.offset(...)) instead — see RenderNode.
    return m
}

// ── Typography helpers ────────────────────────────────────────────────────────

private fun fontWeightProp(props: Map<String, Any?>): FontWeight? =
    when (props["font_weight"] as? String) {
        "bold"     -> FontWeight.Bold
        "semibold" -> FontWeight.SemiBold
        "medium"   -> FontWeight.Medium
        "light"    -> FontWeight.Light
        "thin"     -> FontWeight.Thin
        else       -> null
    }

private fun textAlignProp(props: Map<String, Any?>): TextAlign? =
    when (props["text_align"] as? String) {
        "center" -> TextAlign.Center
        "right"  -> TextAlign.End
        else     -> null
    }

// Recursively convert org.json.JSONObject/JSONArray trees to plain Kotlin
// Map<String, Any?> / List<Any?> so they're usable by code that expects
// Kotlin collections (e.g. MobCanvas's "draw" op list).
private fun jsonObjectToMap(obj: JSONObject): Map<String, Any?> {
    val result = mutableMapOf<String, Any?>()
    for (key in obj.keys()) {
        result[key] = jsonValueToKotlin(obj.get(key))
    }
    return result
}

private fun jsonValueToKotlin(v: Any?): Any? = when (v) {
    is JSONObject -> jsonObjectToMap(v)
    is JSONArray  -> (0 until v.length()).map { i -> jsonValueToKotlin(v.get(i)) }
    JSONObject.NULL -> null
    else -> v
}

private fun fontFamilyProp(props: Map<String, Any?>, context: android.content.Context?): FontFamily? {
    val name = props["font"] as? String ?: return null
    // Custom fonts ship uncompressed in res/font/<normalized>.ttf (build-copied
    // from priv/fonts/ + plugin assets.fonts). Normalise the prop the same way
    // the build named the resource, look it up by id, and load it as a Typeface.
    // Fall back to a system family name (sans-serif, monospace, …), then null.
    if (context != null) {
        var resName = name.lowercase().replace(Regex("[^a-z0-9_]"), "_")
        if (!resName.matches(Regex("^[a-z].*"))) resName = "f_$resName"
        val resId = context.resources.getIdentifier(resName, "font", context.packageName)
        if (resId != 0) {
            try {
                val tf = androidx.core.content.res.ResourcesCompat.getFont(context, resId)
                if (tf != null) return FontFamily(tf)
            } catch (_: Exception) { }
        }
    }
    return try { FontFamily(Typeface.create(name, Typeface.NORMAL)) }
    catch (_: Exception) { null }
}

// ── Tab bar helpers ───────────────────────────────────────────────────────────

// Logical icon name → Material Icon. Mirrors the iOS sfSymbolName/2 lookup so
// the same Elixir tab declaration ("history", "qr_code", etc.) renders a
// platform-native icon on each side. Falls back to a visible Star for unknown
// names so missing mappings show up in the UI rather than failing silently.
private fun materialIconForLogical(logical: String): androidx.compose.ui.graphics.vector.ImageVector =
    when (logical) {
        "home"      -> Icons.Filled.Home
        "history"   -> Icons.Filled.History
        "list"      -> Icons.Filled.List
        "qr_code"   -> Icons.Filled.QrCode
        "link"      -> Icons.Filled.Link
        "snowflake" -> Icons.Filled.AcUnit
        "star"      -> Icons.Filled.Star
        "settings"  -> Icons.Filled.Settings
        "search"    -> Icons.Filled.Search
        "user"      -> Icons.Filled.Person
        else        -> Icons.Filled.Star
    }

private fun tabDefsProp(props: Map<String, Any?>): List<Map<String, String>> {
    return when (val raw = props["tabs"]) {
        is JSONArray -> (0 until raw.length()).map { i ->
            val obj = raw.getJSONObject(i)
            mapOf("id" to obj.optString("id"), "label" to obj.optString("label"), "icon" to obj.optString("icon"))
        }
        else -> emptyList()
    }
}

// ── Prop extraction ───────────────────────────────────────────────────────────

// Vertical alignment for Row from the `align:` prop — :top / :center / :bottom
// (atom from Elixir arrives as a String). Defaults to CenterVertically because
// that matches the most common visual expectation (e.g. icon next to title);
// opt back into Top with align: :top.
private fun rowAlignProp(props: Map<String, Any?>): Alignment.Vertical =
    when (props["align"] as? String) {
        "top"    -> Alignment.Top
        "bottom" -> Alignment.Bottom
        else     -> Alignment.CenterVertically
    }

// 2D alignment for Box content — same string keys as iOS so the
// renderer doesn't have to discriminate per platform.
private fun boxAlignProp(props: Map<String, Any?>): Alignment =
    when (props["align"] as? String) {
        "center"          -> Alignment.Center
        "top"             -> Alignment.TopCenter
        "top_center"      -> Alignment.TopCenter
        "top_trailing"    -> Alignment.TopEnd
        "leading"         -> Alignment.CenterStart
        "trailing"        -> Alignment.CenterEnd
        "bottom"          -> Alignment.BottomCenter
        "bottom_leading"  -> Alignment.BottomStart
        "bottom_center"   -> Alignment.BottomCenter
        "bottom_trailing" -> Alignment.BottomEnd
        else              -> Alignment.TopStart
    }

private fun colorProp(props: Map<String, Any?>, key: String): Color =
    longColorProp(props, key) ?: Color.Unspecified

private fun longColorProp(props: Map<String, Any?>, key: String): Color? =
    when (val v = props[key]) {
        is Long   -> Color(v.toInt())
        is Int    -> Color(v)
        is Double -> Color(v.toLong().toInt())
        else      -> null
    }

private fun sizeProp(props: Map<String, Any?>, key: String): TextUnit =
    when (val v = props[key]) {
        is Double -> v.toFloat().sp
        is Float  -> v.sp
        is Int    -> v.sp
        is Long   -> v.toFloat().sp
        else      -> TextUnit.Unspecified
    }

private fun intProp(props: Map<String, Any?>, key: String): Int? =
    when (val v = props[key]) {
        is Int    -> v
        is Long   -> v.toInt()
        is Double -> v.toInt()
        else      -> null
    }

private fun floatProp(props: Map<String, Any?>, key: String): Float? =
    when (val v = props[key]) {
        is Double -> v.toFloat()
        is Float  -> v
        is Int    -> v.toFloat()
        is Long   -> v.toFloat()
        else      -> null
    }

private fun boolProp(props: Map<String, Any?>, key: String): Boolean? =
    when (val v = props[key]) {
        is Boolean -> v
        is String  -> v == "true"
        else       -> null
    }

// ── Notification broadcast receiver ─────────────────────────────────────────
// Receives alarms from AlarmManager and posts the notification to the system tray.
// Also delivers the event to the running BEAM screen process if one is registered.
class NotificationReceiver : BroadcastReceiver() {
    override fun onReceive(context: android.content.Context, intent: android.content.Intent) {
        val title   = intent.getStringExtra("title") ?: ""
        val body    = intent.getStringExtra("body")  ?: ""
        val id      = intent.getStringExtra("id")    ?: "mob"
        val dataStr = intent.getStringExtra("data")  ?: "{}"

        // Payload MainActivity.onCreate / onNewIntent expect under this key; they
        // forward it to the BEAM (delivered now if running, else on next boot).
        val json = """{"id":"$id","title":"$title","body":"$body","source":"local","data":$dataStr}"""

        // Tap action: bring MainActivity (singleTop) to the foreground carrying
        // the payload. Without a content intent the tap is a no-op.
        val tapIntent = android.content.Intent(context, MainActivity::class.java).apply {
            flags = android.content.Intent.FLAG_ACTIVITY_NEW_TASK or
                android.content.Intent.FLAG_ACTIVITY_SINGLE_TOP
            putExtra("mob_notification_json", json)
        }
        val contentPi = PendingIntent.getActivity(
            context, id.hashCode(), tapIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)

        val nm = context.getSystemService(android.content.Context.NOTIFICATION_SERVICE) as NotificationManager
        val notif = NotificationCompat.Builder(context, io.mob.plugin.MobNotifyHub.CHANNEL_ID)
            .setSmallIcon(android.R.drawable.ic_dialog_info)
            .setContentTitle(title)
            .setContentText(body)
            .setContentIntent(contentPi)
            .setAutoCancel(true)
            .build()
        nm.notify(id.hashCode(), notif)
    }

}
