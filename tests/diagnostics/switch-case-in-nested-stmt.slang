//DIAGNOSTIC_TEST:SIMPLE(diag=CHECK):

// A `case` or `default` nested inside another statement of a `switch` body
// (a block, an `if`, a loop) is not a label of that `switch`: it bypasses the
// duplicate-case and multiple-default checks, so the compiler must reject it
// instead of silently emitting invalid target code.

RWStructuredBuffer<int> outputBuffer;

[numthreads(1, 1, 1)]
void duplicateCaseInNestedBlock(uint3 tid : SV_DispatchThreadID)
{
    switch (int(tid.x))
/*CHECK:
    ^^^^^^ the enclosing 'switch' statement
*/
    {
    case 0:
        {
    case 0:
/*CHECK:
    ^^^^ case not directly in switch body
    ^^^^ 'case' must appear directly in the body of the 'switch' statement
*/
        outputBuffer[0] = 1;
        }
        break;
    }
}

[numthreads(1, 1, 1)]
void caseInIfStmt(uint3 tid : SV_DispatchThreadID)
{
    switch (int(tid.x))
/*CHECK:
    ^^^^^^ the enclosing 'switch' statement
*/
    {
    case 0:
        outputBuffer[0] = 1;
        if (tid.y == 0)
        {
    case 1:
/*CHECK:
    ^^^^ case not directly in switch body
    ^^^^ 'case' must appear directly in the body of the 'switch' statement
*/
            outputBuffer[0] = 2;
        }
        break;
    }
}

[numthreads(1, 1, 1)]
void caseInLoopBody(uint3 tid : SV_DispatchThreadID)
{
    switch (int(tid.x))
/*CHECK:
    ^^^^^^ the enclosing 'switch' statement
*/
    {
    case 0:
        for (int i = 0; i < 2; i++)
        {
    case 1:
/*CHECK:
    ^^^^ case not directly in switch body
    ^^^^ 'case' must appear directly in the body of the 'switch' statement
*/
            outputBuffer[0] = 1;
        }
        break;
    }
}

[numthreads(1, 1, 1)]
void defaultInNestedBlock(uint3 tid : SV_DispatchThreadID)
{
    switch (int(tid.x))
/*CHECK:
    ^^^^^^ the enclosing 'switch' statement
*/
    {
    case 0:
        {
    default:
/*CHECK:
    ^^^^^^^ default not directly in switch body
    ^^^^^^^ 'default' must appear directly in the body of the 'switch' statement
*/
        outputBuffer[0] = 1;
        }
        break;
    }
}

[numthreads(1, 1, 1)]
void validSwitch(uint3 tid : SV_DispatchThreadID)
{
    switch (int(tid.x))
    {
    case 0:
    case 1:
        outputBuffer[0] = 1;
        break;
    default:
        outputBuffer[0] = 2;
        break;
    }
}
