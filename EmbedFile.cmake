function (EmbedFile FILE HEADER VAR)
    if (ANDROID)
        # Android NDK r27c Clang does not implement the C++26 #embed
        # preprocessing directive. Generate a standard C++ byte array instead.
        # This keeps the NNUE embedded in the executable and requires no
        # runtime network file or additional linker flags.
        file(READ "${FILE}" DATA HEX)
        string(REGEX REPLACE "(..)" "0x\\1, " HEX_DATA "${DATA}")

        set(EmbedFileContent "
#ifndef EMBED_FILE_${VAR}_H
#define EMBED_FILE_${VAR}_H

constexpr unsigned char _${VAR}Data[] = { ${HEX_DATA} };
static_assert(sizeof(_${VAR}Data) > 1, \"Embedded file must not be empty\");

#endif // EMBED_FILE_${VAR}_H
        ")
    else ()
        # Preserve the existing native compiler path unchanged.
        set(EmbedFileContent "
#ifndef EMBED_FILE_${VAR}_H
#define EMBED_FILE_${VAR}_H

constexpr unsigned char _${VAR}Data[] = {
    #embed \"${FILE}\"
};

#endif // EMBED_FILE_${VAR}_H
        ")
    endif ()

    get_filename_component(HEADER_DIR "${HEADER}" DIRECTORY)
    file(MAKE_DIRECTORY "${HEADER_DIR}")
    file(WRITE "${HEADER}" "${EmbedFileContent}")
endfunction ()
