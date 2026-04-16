import { NextResponse } from "next/server";

export const runtime = "nodejs"; // ✅ IMPORTANT (not edge)

export async function POST(req: Request) {
  try {
    const formData = await req.formData();

    const response = await fetch("http://127.0.0.1:5000/predict", {
      method: "POST",
      body: formData,
    });

    const result = await response.json();

    return NextResponse.json(result);
  } catch (error: any) {
    console.error("❌ Error:", error);

    return NextResponse.json({
      isRetinal: false,
      confidence: 0,
      reason: "Cannot connect to ML backend",
    });
  }
}