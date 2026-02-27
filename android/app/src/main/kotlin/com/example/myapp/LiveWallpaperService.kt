package com.example.myapp

import android.content.Context
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Path
import android.os.Handler
import android.os.Looper
import android.service.wallpaper.WallpaperService
import android.view.SurfaceHolder
import com.google.firebase.database.DataSnapshot
import com.google.firebase.database.DatabaseError
import com.google.firebase.database.FirebaseDatabase
import com.google.firebase.database.ValueEventListener
import com.google.firebase.FirebaseApp

class LiveWallpaperService : WallpaperService() {

    override fun onCreateEngine(): Engine {
        return LiveWallpaperEngine()
    }

    private inner class LiveWallpaperEngine : Engine() {

        private val handler = Handler(Looper.getMainLooper())
        private var drawingPath: MutableList<Pair<Path, Paint>> = mutableListOf()

        init {
            // Initialisation de Firebase
            if (FirebaseApp.getApps(applicationContext).isEmpty()) {
                FirebaseApp.initializeApp(applicationContext)
            }
            loadSessionAndListen()
        }

        private fun loadSessionAndListen() {
            val prefs = getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
            val sessionId = prefs.getString("flutter.current_session_id", null)

            if (sessionId != null) {
                val database = FirebaseDatabase.getInstance().getReference("sessions/$sessionId/lines")
                database.addValueEventListener(object : ValueEventListener {
                    override fun onDataChange(snapshot: DataSnapshot) {
                        drawingPath.clear()
                        snapshot.children.forEach { lineSnapshot ->
                            val points = lineSnapshot.child("points").children.map {
                                Pair(it.child("dx").getValue(Float::class.java)!!, it.child("dy").getValue(Float::class.java)!!)
                            }
                            val color = lineSnapshot.child("color").getValue(Int::class.java)!!
                            val strokeWidth = lineSnapshot.child("strokeWidth").getValue(Float::class.java)!!

                            val paint = Paint().apply {
                                this.color = color
                                this.strokeWidth = strokeWidth
                                style = Paint.Style.STROKE
                                strokeJoin = Paint.Join.ROUND
                                strokeCap = Paint.Cap.ROUND
                            }

                            val path = Path()
                            if (points.isNotEmpty()) {
                                path.moveTo(points.first().first, points.first().second)
                                for (i in 1 until points.size) {
                                    path.lineTo(points[i].first, points[i].second)
                                }
                            }
                            drawingPath.add(Pair(path, paint))
                        }
                        drawFrame()
                    }

                    override fun onCancelled(error: DatabaseError) {
                        // Gestion de l'erreur
                    }
                })
            }
        }

        override fun onSurfaceCreated(holder: SurfaceHolder) {
            super.onSurfaceCreated(holder)
            drawFrame()
        }

        fun drawFrame() {
            val holder = surfaceHolder
            var canvas: Canvas? = null
            try {
                canvas = holder.lockCanvas()
                if (canvas != null) {
                    canvas.drawColor(Color.WHITE) // Fond blanc
                    drawingPath.forEach { (path, paint) ->
                        canvas.drawPath(path, paint)
                    }
                }
            } finally {
                if (canvas != null) {
                    holder.unlockCanvasAndPost(canvas)
                }
            }
        }

        override fun onVisibilityChanged(visible: Boolean) {
            if (visible) {
                loadSessionAndListen() // Recharge au cas où la session a changé
            } 
        }
    }
}
